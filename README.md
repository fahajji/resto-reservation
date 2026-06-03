# Projet PRBD 2526 - Groupe g01 - ReserVite

## Notes de version

Côté Frontend (Flutter & Riverpod) : L'interface et le parcours utilisateur ont été soignés pour correspondre le plus fidèlement possible aux exigences de l'énoncé. L'architecture respecte strictement le schéma imposé avec une séparation claire entre les Vues, les Providers et les Services API. Toutes les fonctionnalités fonctionnent comme dans la vidéo de présentation.

Côté Backend (PostgreSQL & PostgREST) : Toutes les contraintes, les fonctions de validation et les règles métier demandées sont implémentées directement dans la base de données. L'architecture respecte les attentes du cahier des charges..

Sécurité & Organisation : L'architecture de la base de données suit la structure des règles métier (BR-01 à BR-14) fournie par l'énoncé. De notre côté, nous avons découpé et organisé proprement les fonctions de vérification (04.00_checks.sql) et les API (05_endpoints.sql) selon les besoins de l'application. Les droits des rôles client et manager restent strictement isolés grâce aux jetons JWT.

### Liste des utilisateurs et mots de passes

| email                 | password     | rôle      |
|-----------------------|--------------|-----------|
| `boverhaegen@epfc.eu` | `Password1,` | `manager` |
| `bepenelle@epfc.eu`   | `Password1,` | `manager` |
| `xapigeolet@epfc.eu`  | `Password1,` | `client`  |
| `mamichel@epfc.eu`    | `Password1,` | `client`  |
| `brlacroix@epfc.eu`   | `Password1,` | `manager` |
| `client@epfc.eu`      | `Password1,` | `client`  |
| `manager@epfc.eu`     | `Password1,` | `manager` |

### Liste des bugs connus

* Aucun bug bloquant n'a été détecté lors de nos tests de parcours utilisateur.
* J'ai testé les triggers avec des tests unitaires, Cependant, n'ayant pas pu tester toutes les combinaisons possibles, il est fort probable que des cas particuliers provoquent des erreurs. 
* 

### Liste des fonctionnalités supplémentaires

Aucune fonctionnalité supplémentaire. 

### Divers

...