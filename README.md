# webserv

`webserv` est un serveur HTTP/1.1 écrit en C++98 dans le cadre du Common Core
42. Le projet reproduit les bases d'un serveur web: sockets TCP, connexions non
bloquantes, multiplexing avec `epoll`, parsing HTTP, routage par configuration,
fichiers statiques, pages d'erreur et exécution de scripts CGI.

Projet réalisé à deux par `fsulvac` ([sf-42](https://github.com/sf-42)) et `mguy`, à 42 Lyon.

Le but n'est pas d'utiliser une librairie web moderne, mais de construire les
couches importantes du backend à la main.

## Sommaire

- [Aperçu du site](#aperçu-du-site)
- [Fonctionnalités](#fonctionnalités)
- [Architecture](#architecture)
- [Cycle d'une requête](#cycle-dune-requête)
- [Installation](#installation)
- [Utilisation](#utilisation)
- [Configuration](#configuration)
- [Routes de démonstration](#routes-de-démonstration)
- [Makefile](#makefile)
- [Structure](#structure)

## Aperçu du site

| Gestion des fichiers | Envoi d'un fichier |
| --- | --- |
| ![Page d'accueil avec la liste des fichiers](docs/images/01-accueil.png) | ![Message de succès après l'envoi de rapport-42.txt](docs/images/02-upload.png) |

| Page d'erreur personnalisée |
| --- |
| ![Page d'erreur 404](docs/images/03-erreur-404.png) |

## Fonctionnalités

| Domaine | Implémentation |
| --- | --- |
| Réseau | Sockets TCP, `bind`, `listen`, `accept`, file descriptors non bloquants |
| Multiplexing | Boucle événementielle basée sur `epoll` |
| HTTP | Parsing de la request-line, headers, query string et body |
| Configuration | Fichier `.conf` avec blocs `server` et `location` |
| Routage | Sélection de la `location` correspondant à l'URL |
| Méthodes | Gestion de `GET`, `POST` et `DELETE` selon la configuration |
| Statique | Service de fichiers HTML, images et assets |
| CGI | Exécution via `fork`, `execve`, pipes stdin/stdout et timeout |
| Upload | Script CGI Python pour ajouter des fichiers |
| Fichiers | Listing, téléchargement et suppression via CGI |
| Erreurs | Réponses HTTP et pages personnalisées |
| Limites | `client_max_body_size` pour refuser les bodies trop grands |

## Architecture

```mermaid
flowchart LR
    Client["Client HTTP<br/>navigateur / curl"] -->|"HTTP/1.1"| Manager["ServerManager<br/>epoll global"]
    Manager --> ServerA["Server<br/>127.0.0.1:8080"]
    Manager --> ServerB["Server<br/>127.0.0.1:8081"]
    ServerA --> Request["Request<br/>parsing HTTP"]
    ServerB --> Request
    Request --> Router["Location router"]
    Router --> Static["Fichiers statiques"]
    Router --> CGI["CGI Python"]
    Static --> Response["Réponse HTTP"]
    CGI --> Response
    Response --> Client
```

### Modules principaux

| Module | Responsabilité |
| --- | --- |
| `main.cpp` | Charge la configuration et démarre le manager |
| `ConfigParser` | Parse les blocs `server`, `location` et leurs directives |
| `ServerManager` | Crée l'`epoll` global et distribue les événements |
| `Server` | Gère sockets, clients, routage, réponses, statique et CGI |
| `Request` | Parse la requête HTTP et extrait headers, body et query string |
| `websites/` | Contient les pages HTML, assets, erreurs et scripts CGI |

## Cycle d'une requête

```mermaid
sequenceDiagram
    participant C as Client
    participant SM as ServerManager
    participant S as Server
    participant R as Request
    participant FS as Fichiers
    participant CGI as CGI

    C->>SM: Connexion ou données HTTP
    SM->>S: Evénement epoll
    alt Nouveau client
        S->>S: accept()
        S->>S: setNonBlocking()
        S->>SM: Ajout du fd client dans epoll
    else Requête HTTP
        S->>R: parseHeader()
        R-->>S: method, path, headers, body
        S->>S: Vérifie client_max_body_size
        S->>S: Résout la location
        alt Fichier statique
            S->>FS: Lecture ou suppression
            FS-->>S: Contenu ou erreur
        else CGI
            S->>CGI: fork + execve + pipes
            CGI-->>S: Sortie CGI
        end
        S-->>C: Réponse HTTP/1.1
    end
```

## Installation

### Prérequis

- Linux ou environnement compatible Linux
- `make`
- Compilateur C++ compatible C++98
- Python 3 pour le CGI de démonstration

Le projet utilise `<sys/epoll.h>`, donc il ne compile pas directement sur macOS.
Pour macOS, il faut utiliser une VM Linux, Docker ou l'environnement Linux de
l'école.

### Compilation

```bash
make
```

### Nettoyage

```bash
make clean
make fclean
make re
```

## Utilisation

Lancer avec la configuration par défaut du code:

```bash
./webserv
```

Lancer avec le fichier de configuration principal:

```bash
./webserv config/default.conf
```

Ou directement avec le Makefile:

```bash
make run
```

Changer le fichier de configuration au lancement:

```bash
make run CONFIG=config/slowcgi.conf
```

Avec `config/default.conf`, deux serveurs sont lancés:

| Serveur | URL |
| --- | --- |
| `chupitos` | `http://127.0.0.1:8080` |
| `localhost` | `http://127.0.0.1:8081` |

## Configuration

La configuration s'inspire de nginx: un ou plusieurs blocs `server`, chacun avec
ses directives globales et ses blocs `location`.

```conf
server {
    listen 8080;
    host 127.0.0.1;
    server_name localhost;
    root websites/1/;
    index index.html;
    client_max_body_size 1048576;
    error_page 404 error_404.html

    location / {
        methods GET POST DELETE;
        root websites/1/;
        autoindex on;
    }

    location /cgi-bin/ {
        methods GET POST DELETE;
        root /websites/1/cgi-bin/;
        index default.py;
    }
}
```

### Directives supportées

| Directive | Scope | Description |
| --- | --- | --- |
| `listen` | `server` | Port TCP à écouter |
| `host` | `server` | Adresse de l'hôte |
| `server_name` | `server` | Nom logique du serveur |
| `root` | `server`, `location` | Dossier racine des fichiers |
| `index` | `server`, `location` | Fichier servi par défaut |
| `client_max_body_size` | `server` | Taille maximale du body |
| `error_page` | `server` | Page personnalisée pour un code HTTP |
| `methods` | `location` | Méthodes HTTP autorisées |
| `autoindex` | `location` | Option parsée dans les locations |
| `redirect` | `location` | Option parsée dans les locations |

## Routes de démonstration

Le site de démonstration utilise `websites/1/cgi-bin/default.py` pour gérer les
fichiers présents dans `websites/1/files/`.

| Action | Méthode | Endpoint |
| --- | --- | --- |
| Page d'accueil | `GET` | `/` |
| Lister les fichiers | `GET` | `/cgi-bin/default.py?action=list` |
| Upload | `POST` | `/cgi-bin/default.py?action=upload` |
| Télécharger | `GET` | `/cgi-bin/default.py?action=download&filename=<name>` |
| Supprimer | `DELETE` | `/cgi-bin/default.py?action=delete&filename=<name>` |

### Exemples `curl`

```bash
curl http://127.0.0.1:8080/
```

```bash
curl http://127.0.0.1:8080/cgi-bin/default.py?action=list
```

```bash
curl -X POST \
  -F "file=@README.md" \
  http://127.0.0.1:8080/cgi-bin/default.py?action=upload
```

```bash
curl -X DELETE \
  "http://127.0.0.1:8080/cgi-bin/default.py?action=delete&filename=README.md"
```

## Makefile

Le Makefile affiche l'ASCII art du projet, vérifie que la compilation se fait sur
Linux et fournit plusieurs targets pratiques.

| Commande | Description |
| --- | --- |
| `make` | Compile `webserv` |
| `make run` | Compile puis lance avec `config/default.conf` |
| `make run CONFIG=path.conf` | Lance avec une configuration choisie |
| `make debug` | Recompile avec symboles debug |
| `make asan` | Recompile avec AddressSanitizer |
| `make valgrind` | Recompile puis lance sous Valgrind |
| `make clean` | Supprime les fichiers objets |
| `make fclean` | Supprime objets et binaire |
| `make re` | Nettoie puis recompile |
| `make help` | Affiche l'aide du Makefile |

## Structure

```text
.
├── Makefile
├── README.md
├── config/
│   ├── default.conf
│   └── slowcgi.conf
├── include/
│   └── includes.hpp
├── src/
│   ├── main.cpp
│   ├── ConfigParser/
│   ├── Request/
│   ├── Server/
│   └── ServerManager/
└── websites/
    ├── 1/
    │   ├── index.html
    │   ├── cgi-bin/
    │   │   └── default.py
    │   ├── errors_pages/
    │   │   └── error_404.html
    │   └── files/
    └── 2/
        └── index.html
```

## Points clés du projet

- Architecture événementielle avec `epoll`.
- Gestion de plusieurs serveurs à partir d'un fichier `.conf`.
- Parsing manuel des requêtes HTTP.
- Séparation entre configuration, réseau, parsing, routage et CGI.
- Exécution CGI avec environnement, pipes et timeout.
- Démonstration complète: upload, listing, téléchargement et suppression.

---

Projet 42 orienté backend bas niveau: réseau Unix, protocole HTTP, fichiers,
processus et configuration.
