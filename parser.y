%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

extern int yylineno;
extern int col;
extern FILE *yyin;
int yylex();

char nom_automate[50];
char buffer_trace[20000] = "";

char alphabets[50][50];
int nb_alphabets = 0;

char etats[50][50];   
int nb_etats = 0;

char etat_initial[50];

char etats_finaux[50][50];  
int nb_finaux = 0;

char trans_depart[50][50]; 
char trans_symbole[50][50]; 
char trans_arrivee[50][50];
int nb_trans = 0;
char mot_a_tester[50] = "";
int deja_vu_alpha=0,deja_vu_etats=0,deja_vu_init=0,deja_vu_fin=0,deja_vu_trans=0;

void yyerror(char *msg) {
    printf("\nerreur syntaxique (ligne %d, colonne %d) : %s\n", yylineno, col, msg);
    exit(1);
}

void ajouter_trace(char *txt) {
    strcat(buffer_trace, txt);
}

void verifier_etat(char *nom) {
    int trouve = 0;
    for(int i=0;i<nb_etats; i++) {
        if(strcmp(etats[i],nom) == 0) {
            trouve=1;
            break;
        }
    }
    if(!trouve) {
        printf("\nerreur semantique (Ligne %d): L'etat '%s' n'est pas declaree\n", yylineno, nom);
        exit(1);
    }
}
%}

%union {
    char *str;
}

%token <str> ID CHAINE
%token AUTOMATE ALPHABET ETATS INITIAL_TOK FINAUX TRANSITIONS VERIFIER
%token ACCOLADE_OUV ACCOLADE_FER POINT_VIRGULE EGAL VIRGULE DEUX_POINTS FLECHE GUILLEMET

%start programme

%%

programme:
    { 
     ajouter_trace("PROGRAM\n");
    } 
    declaration verification
    ;

declaration:
    AUTOMATE ID { 
        strcpy(nom_automate, $2);
        char tmp[100];
        sprintf(tmp, "  AUTOMATE\n    IDENT: %s\n", $2); 
       ajouter_trace(tmp);
    } ACCOLADE_OUV corps ACCOLADE_FER
    ;

corps:
    instruction corps
    | instruction
    ;

instruction:
    ALPHABET EGAL ACCOLADE_OUV {
          ajouter_trace("    ALPHABET\n"); 
       } 
   l_alpha ACCOLADE_FER POINT_VIRGULE { 
        if(deja_vu_alpha == 1) {
                printf("\nErreur Semantique (Ligne %d): Alphabet deja declare \n", yylineno); 
                exit(1);  
          }
        deja_vu_alpha=1; 
    }
    |
    ETATS EGAL ACCOLADE_OUV {
          ajouter_trace("    ETATS\n"); 
     }
   l_etats ACCOLADE_FER POINT_VIRGULE { 
        if(deja_vu_etats == 1) {
          printf("\nerreur semantique (Ligne %d): Etat deja declare \n", yylineno); 
          exit(1);
        }
        deja_vu_etats=1; 
    }
    |
    INITIAL_TOK EGAL ID POINT_VIRGULE { 
        if(deja_vu_init == 1) { 
           printf("\nerreur semantique (Ligne %d): Initial deja declare \n", yylineno); 
          exit(1);
        }

        verifier_etat($3);
        deja_vu_init=1; 
        strcpy(etat_initial, $3);
        char tmp[100];
        sprintf(tmp, "    INITIAL\n      IDENT: %s\n", $3); 
      ajouter_trace(tmp);
    }
    | FINAUX EGAL ACCOLADE_OUV { 
           ajouter_trace("    FINAUX\n"); 
         } 
     l_finaux ACCOLADE_FER POINT_VIRGULE { 
        if(deja_vu_fin == 1) {
          printf("\nerreur semantique (Ligne %d): Finaux deja declares \n", yylineno);
          exit(1); 
         }
        deja_vu_fin=1; 
    }
    |
    TRANSITIONS EGAL ACCOLADE_OUV { 
         ajouter_trace("    TRANSITIONS\n"); 
     } 
    l_trans ACCOLADE_FER POINT_VIRGULE { 
        if(deja_vu_trans == 1) { 
          printf("\nerreur semantique (Ligne %d): Transitions deja declaree\n", yylineno); 
          exit(1);
        }
        deja_vu_trans=1; 
    }
    ;

l_alpha:
    ID { 
        for(int k=0; k<nb_alphabets; k++) 
          if(strcmp(alphabets[k], $1) == 0) {
          printf("\nerreur semantique (Ligne %d): Symbole '%s' est deja declare\n", yylineno, $1);
            exit(1);
        }
        strcpy(alphabets[nb_alphabets++], $1); 
        char tmp[100];
        sprintf(tmp, "      IDENT: %s\n", $1);
        ajouter_trace(tmp); 
    }
    |
    ID VIRGULE l_alpha { 
        for(int k=0; k<nb_alphabets; k++) 
         if(strcmp(alphabets[k], $1) == 0) {
            printf("\nerreur semantique (Ligne %d): Symbole '%s' deja declare \n", yylineno, $1);
            exit(1);
        }
        strcpy(alphabets[nb_alphabets++], $1); 
        char tmp[100];
        sprintf(tmp, "      IDENT: %s\n", $1); 
        ajouter_trace(tmp); 
    }
    ;

l_etats:
    ID { 
        for(int k=0; k<nb_etats; k++)
           if(strcmp(etats[k], $1) == 0) {
            printf("\nerreur semantique (Ligne %d): Etat '%s' deja declare  \n", yylineno, $1);
            exit(1);
        }
        strcpy(etats[nb_etats++], $1); 
        char tmp[100];
        sprintf(tmp, "      IDENT: %s\n", $1); 
        ajouter_trace(tmp); 
    }
    |
    ID VIRGULE l_etats { 
        for(int k=0; k<nb_etats; k++)
            if(strcmp(etats[k], $1) == 0) {
            printf("\nerreur semantique (Ligne %d): Etat '%s' deja declare  \n", yylineno, $1);
            exit(1);
        }
        strcpy(etats[nb_etats++], $1); 
        char tmp[100];
        sprintf(tmp, "      IDENT: %s\n", $1); 
       ajouter_trace(tmp); 
    }
    ;

l_finaux:
    ID { 
        verifier_etat($1);
        strcpy(etats_finaux[nb_finaux++], $1); 
        char tmp[100];
        sprintf(tmp, "      IDENT: %s\n", $1); 
       ajouter_trace(tmp); 
    }
    |
    ID VIRGULE l_finaux { 
        verifier_etat($1);
        strcpy(etats_finaux[nb_finaux++], $1); 
        char tmp[100];
        sprintf(tmp, "      IDENT: %s\n", $1); 
       ajouter_trace(tmp); 
    }
    ;

l_trans:
    une_tr l_trans
    | une_tr
    ;

une_tr:
    ID DEUX_POINTS ID FLECHE ID POINT_VIRGULE {
        verifier_etat($1);
        verifier_etat($5);

        int sym_ok = 0;
        for(int k=0; k<nb_alphabets; k++)
           if(strcmp(alphabets[k], $3)==0) 
             sym_ok=1;
        if(!sym_ok) {
             printf("\nerreur semantique (Ligne %d): Symbole '%s' inconnu dans l'alphabet \n", yylineno, $3);
             exit(1);
        }

        for(int k=0; k<nb_trans; k++) {
            if(strcmp(trans_depart[k], $1)==0 && strcmp(trans_symbole[k], $3)==0) {
                printf("\nerreur semantique: Transition '%s : %s' deja definie \n", $1, $3);
                exit(1);
            }
        }
        strcpy(trans_depart[nb_trans], $1);
        strcpy(trans_symbole[nb_trans], $3); 
        strcpy(trans_arrivee[nb_trans], $5);
        nb_trans++;
        char tmp[200];
        sprintf(tmp, "      TRANSITION\n        IDENT: %s\n        IDENT: %s\n        IDENT: %s\n", $1, $3, $5);
        ajouter_trace(tmp);
    }
    ;

verification:
    VERIFIER ID CHAINE POINT_VIRGULE {
        strcpy(mot_a_tester, $3);
        char tmp[100]; 
        sprintf(tmp, "  VERIFIER\n    CHAINE: \"%s\"\n", $3); 
       ajouter_trace(tmp);
    }
    ;

%%

int main() {
    yyin = fopen("code.a", "r");
    if(!yyin) {
       printf("Erreur d'ouverture.\n"); 
       return 1; 
     }

    yyparse();
    
    printf("Analyse Lexicale et Syntaxique terminees (succes).\n");
    printf("Analyse Semantique terminee (succes).\n");
    printf("\n~~~ ARBRE SYNTAXIQUE ABSTRAIT (AST) ~~~\n");
    printf("%s", buffer_trace);
    printf("~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~\n");
    printf("\n~~~~~~~~~~~~ TABLE DES SYMBOLES ~~~~~~~~~~~~\n");
    printf("Automate: %s\n\n", nom_automate);
    printf("Etats:\n");
    for(int i=0; i<nb_etats; i++) {
        printf("  - %s", etats[i]);
        if(strcmp(etats[i], etat_initial)==0)
          printf(" [INITIAL]");
        int est_fin = 0;
        for(int j=0; j<nb_finaux; j++) 
          if(strcmp(etats_finaux[j], etats[i])==0) 
            est_fin=1;
        if(est_fin)
          printf(" [FINAL]");
        printf("\n");
    }

    printf("\nAlphabet:\n");
    for(int i=0; i<nb_alphabets; i++) 
         printf("  - %s\n", alphabets[i]);

    printf("\nTransitions:\n");
    for(int i=0; i<nb_trans; i++) 
        printf("  %s --%s--> %s\n", trans_depart[i], trans_symbole[i], trans_arrivee[i]);
    printf("~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~\n");

    if(strlen(mot_a_tester) > 0) {
        printf("\nVerification de mot: %s\n", mot_a_tester);
        char courant[50]; 
        strcpy(courant, etat_initial);
        printf("Etat initial: %s\n", courant);
        int valide = 1;

        for(int i=0;i<strlen(mot_a_tester);i++) {
            char c[2];
            c[0]=mot_a_tester[i];
            c[1]='\0';
            int trouve = 0;
            for(int j=0; j<nb_trans; j++) {
                if(strcmp(trans_depart[j], courant)==0 && strcmp(trans_symbole[j], c)==0) {
                    printf("  '%s' --(%s)--> '%s'\n", courant, c, trans_arrivee[j]);
                    strcpy(courant, trans_arrivee[j]);
                    trouve = 1; 
                    break;
                }
            }
            if(!trouve) { 
             printf("  blocage sur '%s' avec '%s'\n", courant, c);
             valide = 0; 
             break;
             }
        }

        if(valide) {
            int final = 0;
            for(int i=0; i<nb_finaux; i++)
             if(strcmp(etats_finaux[i], courant)==0) 
                 final=1;
            if(final) 
              printf("Acceptee: L'etat '%s' est final.\n", courant);
            else 
              printf("Rejetee: Etat '%s' n'est pas final.\n", courant);
        } 
        else 
          printf("Rejetee: Automate bloque\n");
    }
    return 0;
}