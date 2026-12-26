/*Projet NOVABANK
 * Audit de la qualite de données personnelles*/

/* Phase 1: PROFILING*/

/* Requete 1: Afficher les données des clients */
select client_id, prenom, nom, email, age, ville
from  public.clients_novobank;
/* Requete 2: Afficher les 20 premieres données des clients classées par ordre croissant de l'identifiant du client*/
select *
from public.clients_novobank cn 
order by  client_id asc 
limit 20;
/* Requete 3: Compter le nombre de ligne de la table*/
select count(*)
from public.clients_novobank cn ;
/* Requete 4: Compter le nombre de colonnes de la table */
select count(*) as nb_colonnes
from information_schema.columns 
where table_schema= 'public'
	and table_name='clients_novobank';
/* Requete 5: Afficher les noms des colonnes ainsi que leurs types  de la table*/
select column_name,data_type
from information_schema.columns c 
where table_schema= 'public'
	and table_name='clients_novobank';
/* Requete 6: Afficher les villes classées par ordre alphabetiques et sans repetitions contenues dans la table  */
select distinct ville
from public.clients_novobank cn 
order by ville asc;
/* Requete 7: Compter le nombre de villes sans repetitions*/
select  count(distinct ville)as nb_ville
from public.clients_novobank cn;
/* Requete 8: Determiner l'age minimum des clients */
select min(age) as age_min
from public.clients_novobank cn;
/* Requete 9: Determiner l'age maximum  des clients */
select max(age) as age_max
from public.clients_novobank cn;
/* Requete 10: Calculer la moyenne d'age a deux chiffres apres la virgule des clients */
select round(avg(age)::numeric,2) as age_moyen
from public.clients_novobank cn;
/* Requete 11: Compter le nombre de lignes par ville dans l'ordre decroissant  */
select ville,count(*) as nb_lignes_villes
from clients_novobank cn 
group by ville 
order by nb_lignes_villes desc;
/* Requete 6 */
select distinct ville 
from public.clients_novobank cn 
order by ville asc;
/* Requete 12: Afficher les emails des 100 premieres clients  */
select email
from clients_novobank cn 
order by cn.client_id asc
limit 100;
/* Requete 13: Afficher les nom et prenoms des 100 premiers clients */
select nom,prenom 
from clients_novobank cn 
order by cn.client_id asc
limit 100;
/* Requete 14: Afficher les 100 premiers identifiants de la table */
select client_id 
from clients_novobank cn 
order by cn.client_id asc
limit 100;


/*phase 3: */

/*AUDIT DE COMPLETUDE:DETECTER LES DONNEES MANQUANTES  */

/*Requete 15: Calculer le nombre total de dossiers dont les identifiants sont manquants */
select count(*)as total_id_manquant
from clients_novobank cn 
where cn.client_id is null;
/*L'audit nous releve un pourcentage de 0 qui montre que la regle metier de Novabank est respecté tous les identifiants sont enregistrés */

/* Requete 16: afficher les dossiers clients dont le prenom est vide et ne contient que des espaces  et calculer le nombre total de  ces dossiers */
select *
from clients_novobank cn 
/*btrim me permet d'effacer les espaces au debut et a la fin de chaque champ*/
where nullif (btrim(cn.prenom ),'') is null;

select count(*)
from clients_novobank cn 
where  nullif (btrim(cn.prenom ),'') is null;
/*L'audit nous releve un pourcentage de 0 qui montre que la regle metier de Novabank est respecté tous les clients ont des prenoms qui sont enregistrés */

/* Requete 17: afficher les dossiers clients dont le nom est manquant et calculer le nombre total de  ces dossiers */
select *
from clients_novobank cn 
/*btrim me permet d'effacer les espaces au debut et a la fin de chaque champ sans modifier la donnée source */
where nullif (btrim(cn.nom ),'') is null;

select count(*)
from clients_novobank cn 
where  nullif (btrim(cn.nom ),'') is null;
/*L'audit nous releve un pourcentage de 0 qui montre que la regle metier de Novabank est respecté tous les clients ont des noms qui sont enregistrés */


/* Requete 18: afficher les dossiers clients dont le email est manquant et calculer le nombre total de  ces dossiers */

select *
from clients_novobank cn 
/*btrim me permet d'effacer les espaces au debut et a la fin de chaque champ sans modifier la donnée source */
where nullif (btrim(cn.email  ),'') is null;

select count(*) as total_email_manquant
from clients_novobank cn 
where  nullif (btrim(cn.email),'') is null;
/* L'audit révèle 428 adresses email manquantes, soit 4,28 % des dossiers clients. L'adresse email étant facultative selon les règles métier de NovaBank, ces absences ne constituent pas des anomalies de complétude. Elles peuvent néanmoins limiter les possibilités de communication électronique avec les clients. */

/* Requete 19: afficher les dossiers clients dont l'age est manquant et calculer le nombre total de  ces dossiers */

select *
from clients_novobank cn 
where cn.age is null;

select count(*) as total_age_manquant
from clients_novobank cn 
where  cn.age is null;

/*Requete 20: afficher les dossiers clients dont la ville est manquant et calculer le nombre total de  ces dossiers*/
select *
from clients_novobank cn 
where nullif (btrim(cn.ville),'') is null;

select count(*) as total_villes_manquants
from clients_novobank cn 
where  nullif (btrim(cn.ville),'') is null;
/* L'audit revele 112 villes manquantes ,soit 1,12% des dossiers clients.La ville etant obligatoire selon les regles metier de novabank 
 * Ces absences constituent des anomalies de completude. Ainsi ils peuvent empecher la segmentation geographique des clients et affecter la fiabilité des analyses geographiques */

/*AUDIT D'UNICITE:DETECTER LES DOUBLONS */
/* Requete 21:compter et afficher les dossiers dont l'identifiant n'est pas unique*/
select cn.client_id ,count(*)as total_id_doulons
from clients_novobank cn 
group by cn.client_id 
having count(*)>1;
/*L'audit revele que tout les identifiants sont uniques.
 * Les identifiants devrant etre uniques selon la regle metier de novabank 
 *  aucunes anomalies d'unicité detectés*/

/*Requete 21:compter et afficher les dossiers dont l'adresse e-mail n'est pas unique*/

SELECT cn.email, COUNT(*) AS nombre_apparitions
FROM clients_novobank cn
WHERE NULLIF(BTRIM(cn.email), '') IS NOT NULL
GROUP BY cn.email
HAVING COUNT(*) > 1;

SELECT COUNT(*) AS total_email_doublons
FROM (
    SELECT cn.email
    FROM clients_novobank cn
    WHERE NULLIF(BTRIM(cn.email), '') IS NOT NULL
    GROUP BY cn.email
    HAVING COUNT(*) > 1
) AS resultat;

/*Renvoies la premiere valeur non null */
SELECT COALESCE(SUM(nombre_apparitions), 0) AS total_dossiers_concernes
FROM (
    SELECT cn.email, COUNT(*) AS nombre_apparitions
    FROM clients_novobank cn
    WHERE NULLIF(BTRIM(cn.email), '') IS NOT NULL
    GROUP BY cn.email
    HAVING COUNT(*) > 1
) AS resultat;
/*Calcules le pourcentage */
SELECT ROUND(
    COALESCE(SUM(nombre_apparitions), 0) * 100.0
    / (SELECT COUNT(*) FROM clients_novobank), 2
) AS taux_dossiers_concernes
FROM (
    SELECT cn.email, COUNT(*) AS nombre_apparitions
    FROM clients_novobank cn
    WHERE NULLIF(BTRIM(cn.email), '') IS NOT NULL
    GROUP BY cn.email
    HAVING COUNT(*) > 1
) AS resultat;

select count(*) as total_email_doublons
from (
	select cn.email
	from clients_novobank cn 
	where nullif (btrim(cn.email),'') is not null
	group by cn.email  
	having count(*)>1 
)as resultat;

/* L'audit révèle 94 adresses email distinctes dupliquées.
L'email devant être unique lorsqu'il est renseigné selon
les règles métier de NovaBank, ces doublons constituent
des anomalies d'unicité.

Ils peuvent entraîner une confusion entre les dossiers
clients et un risque de transmission de données
confidentielles à un mauvais destinataire. */

/* AUDIT DE VALIDITE */
/*Requete 28: Afficher et compter les dosssiers clients dont l'age est invalide*/
select cn.nom ,cn.age 
from clients_novobank cn 
where cn.age <0 or cn.age>120;

select count(*) as nombre_dossiers_age_invalides
from clients_novobank cn
where cn.age < 0 or cn.age > 120;

select round(count(*) * 100.0 /
    (select count(*) from clients_novobank), 2)
    as taux_age_invalides
from clients_novobank
where age < 0 or age > 120;

/* L'audit révèle 244 âges invalides parmi les
10 000 dossiers clients, soit un taux d'anomalies de 2,44 %.

Ces âges ne respectent pas la règle métier de NovaBank,
qui impose un âge compris entre 0 et 120 ans inclus.

Ces anomalies peuvent affecter la fiabilité des analyses,
la segmentation de la clientèle et l'éligibilité des
clients à certains services bancaires.

Une vérification des données sources et une action
corrective sont nécessaires pour les dossiers concernés. */

select min(age), max(age)
from clients_novobank;

/*Requete 29:Afficher et compter les dossiers clients dont l'email est invalide */
select cn.client_id, cn.email
from clients_novobank cn
where nullif(btrim(cn.email), '') is not null
and cn.email !~ '^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';

select count(*) as nb_email_invalides
from clients_novobank cn 
where nullif(btrim(cn.email), '') is not null
and cn.email !~ '^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';

select round(
	count(*)*100.0/
	(select count(*) from clients_novobank cn ),2) as taux_nb_email_invalides
from clients_novobank cn 
where nullif(btrim(cn.email), '') is not null
and cn.email !~ '^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
/*L'audit revele 150 emails invalides parmi les 10000 dossiers client, soit 1.5% de taux d'anomalies
  Ces emails ne respectent pas la regle de metier de Novabank qui est d'entrer un mail avec un format
  d'adresse electronique valide.
  Ces anomalies peuvent entraîner des échecs de communication avec les clients et empêcher la transmission 
  d'informations bancaires importantes.
  Une vérification et une correction des adresses concernées sont recommandées.*/

/*Requete 30:Afficher et compter les dossiers clients dont la ville est invalide */
select *
from referentiel_insee
limit 20;

select count(*) as total_lignes
from referentiel_insee;

select distinct typecom
from referentiel_insee;

select column_name, data_type
from information_schema.columns
where table_name = 'referentiel_insee'
and table_schema = 'public';

select cn.client_id , cn.nom ,cn.ville ,ri."LIBELLE" 
from clients_novobank cn 
left join referentiel_insee ri on 
cn.ville = ri."LIBELLE" ;

select cn.client_id , cn.nom ,cn.ville ,ri."LIBELLE"
from clients_novobank cn 
left join referentiel_insee ri on cn.ville =ri."LIBELLE" 
where ri."LIBELLE" is null
and nullif(btrim(cn.ville), '') is not null;

select count(*) as nb_villes_invalides
from ( 
	select cn.client_id , cn.nom ,cn.ville ,ri."LIBELLE"
	from clients_novobank cn 
	left join referentiel_insee ri on cn.ville =ri."LIBELLE" 
	where ri."LIBELLE" is null
	and nullif(btrim(cn.ville), '') is not null
) as resultat;

select round(count(*)*100.0/(select count(*) from clients_novobank cn ),2) as taux_nb_villes_invalides
from( 
	select cn.client_id , cn.nom ,cn.ville ,ri."LIBELLE"
	from clients_novobank cn 
	left join referentiel_insee ri on cn.ville =ri."LIBELLE" 
	where ri."LIBELLE" is null
	and nullif(btrim(cn.ville), '') is not null
)as resultat;

/*L'audit révèle que toutes les villes renseignées dans les dossiers clients correspondent à un libellé du référentiel géographique de l'INSEE.
 Aucune anomalie de validité n'a été détectée, soit un taux d'anomalies de 0 %. Toutefois, 112 dossiers présentent une ville manquante, relevant de l'audit de complétude.*/

/*Requete 31: compter et afficher  les dossiers clients dont l'identifiant est invalide*/
select cn.age,cn.nom 
from clients_novobank cn 
where cn.age <= 0;

select count(*)
from clients_novobank cn 
where cn.age <=0;

select round(count(*)*100.0/(select count(*) from clients_novobank cn ),2)
from clients_novobank cn
where cn.age<=0;

/*Requete 32: Compter et afficher les dossiers clients dont les noms sont invalides*/
select count(*) as nb_noms_invalides
from clients_novobank cn
where nullif(btrim(cn.nom), '') is not null
and cn.nom !~ '^[[:alpha:] ''-]{1,50}$';

/*Requete 33:Compter et afficher les dossiers clients dont les prénoms sont invalides */
select count(*) as nb_prenoms_invalides
from clients_novobank cn
where nullif(btrim(cn.prenom), '') is not null
and cn.prenom !~ '^[[:alpha:] ''-]{1,50}$';

/* phase 3.4 - audit de coherence des donnees
 * tache 31
 *
 * aucune regle de coherence intercolonnes n'a ete retenue
 * lors de la definition des regles metier.
 * aucun controle sql de coherence n'est donc realise
 * dans le perimetre actuel de l'audit.
 */

/*Calcul d'un KPI GLOBAUX: non conformité*/

select
    count(distinct client_id) as nombre_dossiers_non_conformes,
    round(
        count(distinct client_id) * 100.0 /
        (select count(*) from clients_novobank), 2
    ) as taux_non_conformite
from (

    -- villes manquantes
    select cn.client_id
    from clients_novobank cn
    where nullif(btrim(cn.ville), '') is null

    union

    -- emails dupliqués
    select cn.client_id
    from clients_novobank cn
    where cn.email in (
        select email
        from clients_novobank
        where nullif(btrim(email), '') is not null
        group by email
        having count(*) > 1
    )

    union

    -- âges invalides
    select cn.client_id
    from clients_novobank cn
    where cn.age < 0 or cn.age > 120

    union

    -- emails invalides
    select cn.client_id
    from clients_novobank cn
    where nullif(btrim(cn.email), '') is not null
    and cn.email !~ '^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$'

);





