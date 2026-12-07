# Modèle multi-agents FVR — Barkédji, Ferlo

Projet GAMA autonome contenant le modèle et les données spatiales et
climatiques nécessaires à son exécution. Il ne contient pas l'application
Streamlit, les notebooks, les pipelines de machine learning, ni les documents
PDF ou PowerPoint du mémoire.

## Importer et lancer le modèle

1. Installer GAMA Platform.
2. Cloner ou télécharger ce dépôt.
3. Dans GAMA, importer le dossier racine comme projet Eclipse existant.
4. Ouvrir `models/main.gaml` et lancer l'expérience souhaitée dans
   `models/experiments/`.

Les chemins d'entrée et de sortie sont relatifs au modèle. Les fichiers
résultats sont écrits dans `outputs/`, ignoré par Git à l'exception de son
fichier `.gitkeep`.

## Contenu

- `models/` : modèle GAML, agents, environnement et expériences, y compris
  l'expérience d'analyse de sensibilité.
- `data/` : données climatiques, couches SIG, rasters saisonniers NDVI/NDWI et
  occupation du sol effectivement référencés par le modèle.
- `docs/` : protocoles ODD+D et processus comportementaux.
- `outputs/` : destination des sorties générées par GAMA.

Le dossier de données saisonnières `data/_non_utilise/` du dépôt de travail
n'est pas inclus : ces données ne sont pas référencées par les expériences
livrées. Les rasters GeoTIFF sont suivis avec Git LFS.

## Analyse de sensibilité

L'expérience `AnalyseSensibilite` comprend le contrôle stochastique, le
criblage Morris et l'exploration de scénarios. Le fichier
`outputs/scenarios_fvr_animaux_design.csv` doit être créé à partir des facteurs
retenus avant de lancer cette dernière étape. Les expériences de sensibilité
utilisent le forçage climatique livré ; leur interprétation reste conditionnée
à sa vérification et à sa validation.

## Données et limites

Les entrées utilisées doivent être interprétées selon leur provenance et leur
projection, décrites dans `data/README.md` et `docs/ODD+D.md`. Le dépôt ne
transforme pas les sorties simulées en observations de terrain ni en alerte
sanitaire validée.
