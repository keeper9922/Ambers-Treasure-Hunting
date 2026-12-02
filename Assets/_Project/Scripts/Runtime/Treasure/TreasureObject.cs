using System;
using System.Collections.Generic;
using UnityEngine;

[CreateAssetMenu(fileName = "TreasureObject", menuName = "Treasure Objects/Treasure Object")]
[Serializable]
public class TreasureObject : ScriptableObject
{
    public string objectName;
    public FloatRange priceRange;
    public FloatRange spawnDepth;
    public TreasureRarity rarity;
    public List<GameObject> modelPrefabs;
}