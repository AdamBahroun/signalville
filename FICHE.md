# Fiche : chaîne DevOps de SignalVille

Adam Bahroun, Licence 3 DSI, ISET Nabeul. Dépôt : https://github.com/AdamBahroun/signalville

## Architecture

La chaîne couvre `api/` (Node.js 22) et MongoDB 8. `web/` et `mobile/` n'en font pas partie.

```
 Développeur ── branche ── Pull request vers main
                                  │
                      pipeline.yml (GitHub Actions)
                 Tests API ──needs──► Construction de l'image
                 (service mongo:8,      (build, démarrage Compose,
                  rapport JUnit)         scripts/verifier.sh)
                                  │ main protégée : fusion refusée si rouge
                                  ▼
                              main ── tag vX.Y.Z ── release.yml
                                                      │
                          ghcr.io/adambahroun/signalville-api:vX.Y.Z
                          (construite une fois, jamais reconstruite)
                                  │  scripts/deployer.sh vX.Y.Z
                                  ▼
                  compose.staging.yaml : API (port 3001) + MongoDB
                  (base non publiée, volume mongo-data, démarrage
                   conditionné à la santé de Mongo)
```

## Version mise en service

`v1.1.0` : l'image `ghcr.io/adambahroun/signalville-api:v1.1.0` est tirée et démarrée par `bash scripts/deployer.sh v1.1.0`. La route `/health` répond 200 et affiche `"version":"v1.1.0"`.

## Retour arrière

1. Mise en service de `v1.1.0` : `/health` affiche `"version":"v1.1.0"`.
2. Création d'un compte sous `v1.1.0`.
3. Retour arrière : `bash scripts/deployer.sh v1.0.0`. L'image `v1.0.0`, déjà publiée, est simplement redémarrée.
4. Contrôle : le compte créé sous `v1.1.0` se connecte toujours (réponse 200). Les données sont intactes grâce au volume `mongo-data`.

## Pipelines

| Exécution | Adresse |
| --- | --- |
| Pipeline réussi | https://github.com/AdamBahroun/signalville/actions/runs/46151229259 |
| Pipeline en échec (test RG4 : `46.2 !== 46`) | https://github.com/AdamBahroun/signalville/actions/runs/46244237168 |
| Livraison `v1.0.0` | https://github.com/AdamBahroun/signalville/actions/runs/46187347369 |
| Livraison `v1.1.0` | https://github.com/AdamBahroun/signalville/actions/runs/46242738826 |

## Limites assumées

MongoDB sans authentification (protégée seulement par l'absence de port publié). `release.yml` ne relance pas les tests : il suppose un `main` vert, d'où la protection. La protection de `main` est un réglage GitHub, pas un fichier du dépôt.