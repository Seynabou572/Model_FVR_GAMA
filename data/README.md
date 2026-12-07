# Données du modèle FVR — Zone Z3, Barkedji

Chemins attendus par `models/core/donnees_chemins.gaml` (relatifs à ce dossier).

```
data/
├── occsol/
│   ├── raster/
│   │   ├── raster_z3_Ceedu.tif
│   │   ├── raster_z3.tif             (saison Nduungu)
│   │   └── raster_z3_Debbundu.tif    (saison Dabbuunde)
│   ├── shp/
│   │   ├── occsol_z3_Ceedu2025.shp   (utilisé aussi comme OCCSOL_SHP)
│   │   ├── occsol_z3_Nduungu2025.shp
│   │   └── occsol_z3_Dabbuunde2025.shp
│   ├── ndvi/
│   │   ├── NDVI_z3_Ceedu.tif
│   │   ├── NDVI_z3_Nduungu.tif
│   │   └── NDVI_z3_Dabbuunde.tif
│   ├── ndwi/
│   │   ├── NDWI_z3_Ceedu.tif
│   │   ├── NDWI_z3_Nduungu.tif
│   │   └── NDWI_z3_Dabbuunde.tif
│   └── eau_binaire/                  (optionnel, non fourni ; chargement désactivé)
├── sol/
│   └── type_sol_z3.shp
├── vegetation/
│   └── type_vegetation_z3.shp
├── routes/
│   └── chemin_z3.shp
└── climat/
    └── Climat_2025.csv
```

Chaque `.shp` est accompagné de ses fichiers annexes (`.dbf`, `.shx`, `.prj`, `.cpg`).

L'archive `data/routes/chemin.zip` et le fichier de métadonnées QGIS
`zone3_entrainements.qmd` ne sont pas inclus : le modèle utilise le shapefile
`chemin_z3.shp` et n'a pas besoin de ces fichiers.

## Données non livrées

Le jeu saisonnier "Deminaree" présent dans le dépôt de développement est exclu de
ce dépôt autonome : il n'est pas référencé par le modèle et le calendrier
(`calculer_saison` dans `models/core/saisons_occsol.gaml`) ne gère que les trois
saisons Ceedu, Nduungu et Dabbuunde.
