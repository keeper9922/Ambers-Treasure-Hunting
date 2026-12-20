using System;
using TMPro;
using UnityEngine;
using UnityEngine.UI;

namespace Ambers.MetalDetector
{
    public class MetalDetectorUI : MonoBehaviour
    {
        [SerializeField] private global::MetalDetector detector;
        [SerializeField] private Slider signalSlider;
        [SerializeField] private TMP_Text distanceText;
        [SerializeField] private TMP_Text statusText;

        private string _modeText = string.Empty;

        private void OnEnable()
        {
            if (detector == null)
                return;

            MetalDetectorEvents.OnSignalChanged += HandleSignalChanged;
            MetalDetectorEvents.ModeChanged += HandleModeChanged;
            MetalDetectorEvents.DetectionChanged += HandleTreasureDetected;
        }

        private void OnDisable()
        {
            if (detector == null)
                return;

            MetalDetectorEvents.OnSignalChanged -= HandleSignalChanged;
            MetalDetectorEvents.ModeChanged -= HandleModeChanged;
            MetalDetectorEvents.DetectionChanged -= HandleTreasureDetected;
        }

        private void HandleSignalChanged(float signal)
        {
            signalSlider.value = signal;
        }

        private void HandleTreasureDetected(ScanResult? result)
        {
            if (result is not { HasTarget: true })
            {
                ShowNoTarget();
                return;
            }

            var target = result.Value.Target;
            var targetName = target.TryGetComponent<TreasureProp>(out var prop)
                ? prop.treasureObject.objectName
                : target.name;
            statusText.text = $"Обнаружен: {targetName}";
            distanceText.text = $"{result.Value.Distance:F1} м";
        }

        private void ShowNoTarget()
        {
            statusText.text = _modeText;
            distanceText.text = "—";
        }

        private void HandleModeChanged(ScanMode mode)
        {
            _modeText = mode switch
            {
                ScanMode.Disabled => "Металлоискатель выключен",
                ScanMode.Standard => "Режим: Стандарт (Всё)",
                ScanMode.Gold => "Режим: Цветные металлы",
                ScanMode.Precise => "Режим: Повышенная точность",
                _ => throw new ArgumentOutOfRangeException(nameof(mode), mode, null)
            };
            ShowNoTarget();
        }
    }
}