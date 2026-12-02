using System;

public class OnSpawnPointEventArgs : EventArgs
{
    public OnSpawnPointEventArgs(TreasureSpawnpoint spawnpoint)
    {
        this.spawnpoint = spawnpoint;
    }

    public TreasureSpawnpoint spawnpoint { get; }
}