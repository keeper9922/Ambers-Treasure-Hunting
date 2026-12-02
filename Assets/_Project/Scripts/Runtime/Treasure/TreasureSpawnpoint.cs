using _Project.Scripts.Runtime.Treasure;
using UnityEngine;

public class TreasureSpawnpoint : MonoBehaviour
{
    public float radius;

    private void Start()
    {
        TreasureSpawner.OnSpawnPointAdd?.Invoke(new OnSpawnPointEventArgs(this));
    }

    private void OnDrawGizmos()
    {
        Gizmos.color = Color.blue;
        Gizmos.DrawWireSphere(transform.position, radius);
    }
}