# Логирует историю сессии Claude Code в .automated/history/<дата>_<автор>_<сессия>.md
# Вызов: log-history.ps1 prompt  (хук UserPromptSubmit)
#        log-history.ps1 stop    (хук Stop)
# Никогда не блокирует Claude: любые ошибки глотаются, выход всегда 0, stdout пустой.
param([string]$Mode = 'prompt')

$ErrorActionPreference = 'Stop'
try {
    [Console]::InputEncoding = [Text.Encoding]::UTF8
    $raw = [Console]::In.ReadToEnd()
    if (-not $raw) { exit 0 }
    $data = $raw | ConvertFrom-Json

    $projectDir = $env:CLAUDE_PROJECT_DIR
    if (-not $projectDir) { $projectDir = $data.cwd }
    $historyDir = Join-Path $projectDir '.automated/history'
    if (-not (Test-Path $historyDir)) { New-Item -ItemType Directory -Path $historyDir -Force | Out-Null }

    $sid = ([string]$data.session_id)
    $short = if ($sid.Length -ge 8) { $sid.Substring(0, 8) } else { $sid }
    if (-not $short) { $short = 'nosession' }

    $file = Get-ChildItem -Path $historyDir -Filter "*_$short.md" -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($file) {
        $path = $file.FullName
    } else {
        $author = ''
        try { $author = (& git -C $projectDir config user.name 2>$null) } catch {}
        if (-not $author) { $author = $env:USERNAME }
        $author = ($author -replace '[^\p{L}\p{Nd}_-]+', '-').Trim('-')
        $stamp = Get-Date -Format 'yyyy-MM-dd_HHmm'
        $path = Join-Path $historyDir "${stamp}_${author}_$short.md"
        $branch = ''
        try { $branch = (& git -C $projectDir rev-parse --abbrev-ref HEAD 2>$null) } catch {}
        $header = "# Сессия $short`n`n- Автор: $author`n- Начало: $(Get-Date -Format 'yyyy-MM-dd HH:mm')`n- Ветка: $branch`n"
        [IO.File]::WriteAllText($path, $header, (New-Object Text.UTF8Encoding $false))
    }

    $time = Get-Date -Format 'HH:mm'
    $out = ''

    if ($Mode -eq 'prompt') {
        $out = "`n## [$time] Запрос`n`n$($data.prompt)`n"
    }
    else {
        if ($data.stop_hook_active) { exit 0 }
        $texts = New-Object System.Collections.Generic.List[string]
        $files = New-Object System.Collections.Generic.List[string]

        # Идём по транскрипту с конца до последнего настоящего запроса пользователя
        $tp = [string]$data.transcript_path
        if ($tp -and (Test-Path $tp)) {
            $fs = [IO.File]::Open($tp, 'Open', 'Read', 'ReadWrite')
            try {
                $sr = New-Object IO.StreamReader($fs, [Text.Encoding]::UTF8)
                $lines = $sr.ReadToEnd() -split "`n"
            } finally { $fs.Dispose() }

            for ($i = $lines.Count - 1; $i -ge 0; $i--) {
                $line = $lines[$i].Trim()
                if (-not $line) { continue }
                try { $e = $line | ConvertFrom-Json } catch { continue }
                if ($e.isSidechain) { continue }
                if ($e.type -eq 'user') {
                    $c = $e.message.content
                    if ($c -is [string]) { break }
                    $isPrompt = $false
                    foreach ($b in $c) { if ($b.type -eq 'text') { $isPrompt = $true } }
                    if ($isPrompt) { break }
                    continue
                }
                if ($e.type -ne 'assistant') { continue }
                $c = $e.message.content
                for ($j = @($c).Count - 1; $j -ge 0; $j--) {
                    $b = @($c)[$j]
                    if ($b.type -eq 'text' -and $b.text.Trim()) { $texts.Insert(0, $b.text.Trim()) }
                    elseif ($b.type -eq 'tool_use' -and $b.input.file_path -and ($b.name -in 'Edit', 'Write', 'MultiEdit', 'NotebookEdit')) {
                        $fp = [string]$b.input.file_path
                        $rel = $fp.Replace('\', '/')
                        $pd = $projectDir.Replace('\', '/').TrimEnd('/') + '/'
                        if ($rel.StartsWith($pd, [StringComparison]::OrdinalIgnoreCase)) { $rel = $rel.Substring($pd.Length) }
                        if (-not $files.Contains($rel)) { $files.Insert(0, $rel) }
                    }
                }
            }
        }

        $answer = ($texts -join "`n`n")
        if (-not $answer -and $data.last_assistant_message) { $answer = [string]$data.last_assistant_message }
        if (-not $answer -and $files.Count -eq 0) { exit 0 }

        $out = "`n## [$time] Ответ Claude`n`n$answer`n"
        if ($files.Count -gt 0) {
            $out += "`n**Изменённые файлы:** " + (($files | ForEach-Object { "``$_``" }) -join ', ') + "`n"
        }
    }

    [IO.File]::AppendAllText($path, $out, (New-Object Text.UTF8Encoding $false))
} catch {
    # не мешаем работе Claude
}
exit 0
