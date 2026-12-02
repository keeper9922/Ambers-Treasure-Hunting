using System;

public static class MetalDetectorEvents
{
    public static event Action<ScanResult?> DetectionChanged;
    public static event Action<ScanMode> ModeChanged;
    public static event Action<bool> ScanStateChanged;
    public static event Action<float> OnSignalChanged;

    public static void OnScanStateChanged(bool obj)
    {
        ScanStateChanged?.Invoke(obj);
    }

    public static void OnModeChanged(ScanMode obj)
    {
        ModeChanged?.Invoke(obj);
    }

    public static void OnDetectionChanged(ScanResult? obj)
    {
        DetectionChanged?.Invoke(obj);
    }

    public static void OnOnSignalChanged(float obj)
    {
        OnSignalChanged?.Invoke(obj);
    }
}