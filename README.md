# Projet de Reconnaissance d'Automates finis

Ce projet implémente un analyseur d'automates finis à l'aide de Flex et Bison. Il lit une description d'automate depuis le fichier `code.a`, vérifie sa validité lexicale, syntaxique et sémantique, puis affiche les informations de l'automate et vérifie un mot donné.

## Structure du projet

- `lexer.l` : définition des règles lexicales avec Flex.
- `parser.y` : grammaire et actions sémantiques avec Bison.
- `parser.tab.c`, `parser.tab.h`, `lex.yy.c` : fichiers générés par Bison et Flex.
- `code.a` : fichier d'entrée exemple décrivant un automate et un mot à vérifier.
- `ensa.exe` : exécutable compilé (Windows).

## Fonctionnalités

- Analyse lexicale des mots-clés et symboles du langage d'automate.
- Analyse syntaxique de la structure de l'automate.
- Vérification sémantique :
  - pas de doubles déclarations d'alphabet, d'états, de transitions, etc.
  - états utilisés dans les transitions et les états finaux doivent être déclarés.
  - symboles de transition doivent appartenir à l'alphabet.
- Affichage d'un arbre syntaxique abstrait simplifié.
- Affichage de la table des symboles.
- Simulation de l'automate sur un mot donné.

## Format attendu dans `code.a`

Le fichier d'entrée doit contenir une déclaration d'automate puis une instruction de vérification.

Exemple valide :

```text
automate NomAutomate {
    alphabet = {a, b, c};
    etats = {q0, q1, q2};
    initial = q0;
    finaux = {q2};
    transitions = {
        q0 : a -> q1;
        q1 : b -> q2;
        q2 : c -> q0;
    };
}
verifier NomAutomate "ab";
```

### Éléments du langage

- `automate <identifiant> { ... }`
- `alphabet = {symbole1, symbole2, ...};`
- `etats = {etat1, etat2, ...};`
- `initial = <etat>;`
- `finaux = {etat_final1, ...};`
- `transitions = { <etat_depart> : <symbole> -> <etat_arrivee>; ... } ;`
- `verifier <identifiant> "<mot>";`

Les commentaires sont supportés en utilisant `#` pour les commentaires en fin de ligne et `/* ... */` pour les commentaires multi-lignes.

## Compilation

Si vous disposez de Flex et Bison, utilisez les commandes suivantes depuis le répertoire du projet :

```bash
bison -d parser.y
flex lexer.l
gcc parser.tab.c lex.yy.c -lfl -o ensa.exe
```

Sur certains systèmes, la bibliothèque Flex peut être `-lfl` ou `-ll`.

## Exécution

Le programme lit le fichier `code.a` en entrée et affiche le résultat de l'analyse et de la vérification.

```bash
./ensa.exe
```

## Exemple de sortie attendue

Le programme affichera :

- confirmation de la réussite de l'analyse lexicale, syntaxique et sémantique
- l'arbre syntaxique abstrait
- la table des symboles de l'automate
- le résultat de la vérification du mot

## Limitations

- Le nom de fichier d'entrée est codé en dur en tant que `code.a`.
- Le langage ne gère que des automates finis déterministes simples.
- Le mot à vérifier doit être écrit entre guillemets.

## Notes

Pour modifier l'entrée, éditez `code.a` puis relancez l'exécutable.
