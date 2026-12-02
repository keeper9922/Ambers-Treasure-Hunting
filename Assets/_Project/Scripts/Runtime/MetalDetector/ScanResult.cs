using UnityEngine;

public readonly struct ScanResult
{
    public readonly int ConeId;
    public readonly float Distance;

    public ScanResult(
        int coneId,
        Transform target,
        float distance)
    {
        ConeId = coneId;
        Target = target;
        Distance = distance;
    }

    public bool HasTarget => Target != null;
    public Transform Target { get; }
}