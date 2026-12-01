---
title: "3.1. Introducció i pràctica guiada"
parent: "3. Persistència amb JPA i Hibernate"
grand_parent: Persistència en Base de Dades
layout: default
nav_order: 10
---

# 3.1. Introducció i pràctica guiada

En JDBC, per donar d'alta un empleat, preparàvem un `INSERT` i li passàvem els valors de cada columna. En esta pràctica guardarem **Pau Ferrandis Roig** en Desenvolupament a partir d'un objecte Java. Després el recuperarem i li canviarem el departament. En cada operació comprovarem què ha fet Hibernate llegint l'SQL de la consola i les dades que han quedat en SQLite.

## 1. Posada en marxa del projecte

Descarrega i descomprimix el [projecte d'Empleats i Departaments](hibernate-empresa-guiat.zip). Obri el `pom.xml` en IntelliJ com a projecte Maven amb un JDK 17 o posterior. El `pom.xml` declara les biblioteques del projecte, entre elles Hibernate i el controlador JDBC de SQLite.

Obri `src/main/java/ada/empresa/Practica.java` i executa el `main` amb el triangle verd. El directori de treball ha de ser la carpeta on estan el `pom.xml` i `empresa.sqlite`. En este punt, el programa només fa una consulta de recompte per comprovar la connexió. L'última línia que escriu és:

```text
Connexió correcta. Empleats: 6
```

## 2. Mapatge d'Empleat i Departament

Per guardar Pau en Desenvolupament, amb JDBC passaríem el número `2` a la columna `Empleats.IdDepartament`. En Java podem fer que l'atribut `Empleat.departament` continga un objecte `Departament`. Així, una vegada recuperat l'empleat, podem consultar el nom del seu departament. La diferència entre una referència d'objecte i una clau forana és un exemple del **desfasament objecte-relacional**.

El **mapatge** descriu com es correspon una representació amb l'altra. La classe `Empleat` porta `@Entity` perquè JPA puga guardar-ne i recuperar-ne els objectes, `@Table(name = "Empleats")` per indicar la taula i `@Id` en el camp `nif` per indicar la clau primària. En el mateix fitxer, la relació es declara així:

```java
@ManyToOne(fetch = FetchType.LAZY)
@JoinColumn(name = "IdDepartament")
private Departament departament;
```

`@ManyToOne` indica que diversos empleats poden pertànyer al mateix departament. `@JoinColumn` indica que l'identificador del departament s'ha de guardar en `Empleats.IdDepartament`.

**JPA** és l'especificació que definix estes anotacions i les operacions amb entitats. **Hibernate ORM** és el motor que les implementa en el projecte. Quan guardem l'empleat, Hibernate llig el mapatge, obté l'identificador del departament i envia l'`INSERT` a SQLite a través de JDBC.

### Dades inicials

`Departaments.IdDepartament` i `Empleats.NIF` són les claus primàries. `Empleats.IdDepartament` és la clau forana que apunta a `Departaments.IdDepartament`. El NIF es declara com a `VARCHAR(9)` i es guarda com a text. Els identificadors de departament són enters i la columna `Salari` és de tipus `REAL`. El fitxer `empresa.sql` inclou l'estructura i les dades inicials.

**Departaments**

| IdDepartament | NomDepartament | Responsable |
| --- | --- | --- |
| 1 | Recursos Humans | Marta Pérez |
| 2 | Desenvolupament | Jaume Martí |
| 3 | Comptabilitat | Fina Soler |

**Empleats**

| NIF | Nom | Cognoms | Salari | IdDepartament |
| --- | --- | --- | ---: | --- |
| 123456789 | Pep | Martínez González | 2500,50 | 1 |
| 987654321 | Marta | Soler Sánchez | 3000,75 | 2 |
| 111111111 | Fina | Valls Beltran | 3000,75 | 3 |
| 222222222 | Josefa | Beltran Benedito | 3000,75 | 1 |
| 333333333 | Jaume | Valls Abad | 3000,75 | 2 |
| 444444444 | Sergi | Navarro Pérez | 2000,00 | 3 |

Busca Desenvolupament en la primera taula. Prediu quin valor quedarà en `IdDepartament` quan inserim Pau, que encara no figura entre els sis empleats inicials.

## 3. Inserció d'un empleat

Per buscar un departament o guardar un empleat usem un **`EntityManager`**. És l'objecte de JPA amb què el programa fa operacions sobre les entitats. En el codi li diem `em`. Cada gestor manté el seu **context de persistència**, que és el conjunt d'objectes que té sota control en eixe moment.

### D'on ix l'EntityManager?

El `main` crea una **`EntityManagerFactory`**, una fàbrica que obri un gestor cada vegada que li demanem `createEntityManager()`. Amb una sola fàbrica podem guardar l'empleat amb un gestor i recuperar-lo després amb un altre.

```java
public static void main(String[] args) {
    try (EntityManagerFactory emf = Persistence.createEntityManagerFactory("empresa")) {
        comprovaConnexio(emf);
    }
}
```

`Persistence.createEntityManagerFactory("empresa")` inicialitza Hibernate amb la configuració anomenada `empresa`. El nom ix de `src/main/resources/META-INF/persistence.xml`. Maven inclou els fitxers de `src/main/resources` quan executem el projecte, i `META-INF/persistence.xml` és la ruta on JPA busca la configuració. El fitxer indica quin proveïdor s'utilitza, quines classes són entitats i com es connecta a SQLite. Un grup de configuració identificat per un nom s'anomena **unitat de persistència**. El `try (...)` tanca la fàbrica quan ix d'eixe bloc.

### Codi de la inserció

En `Practica.java`, afig `import jakarta.persistence.EntityTransaction;` amb la resta d'imports. Dins de la classe, damunt del `main`, declara la constant:

```java
private static final String NIF = "555555555";
```

Afig el mètode següent dins de la classe, fora del `main` i de `comprovaConnexio()`. El mètode obri un gestor i inicia una **transacció** amb `begin()`. La transacció és el que ens permet confirmar els canvis amb `commit()` o revertir-los amb `rollback()`. En este projecte la unitat usa `RESOURCE_LOCAL`, així que és el nostre codi qui controla eixos passos.

```java
private static void guardaEmpleat(EntityManagerFactory emf) {
    try (EntityManager em = emf.createEntityManager()) {
        EntityTransaction tx = em.getTransaction();
        tx.begin();
        try {
            if (em.find(Empleat.class, NIF) == null) {
                Departament departament = em.find(Departament.class, 2);
                if (departament == null) {
                    throw new IllegalStateException("Falta el departament amb identificador 2");
                }

                Empleat empleat = new Empleat(NIF, "Pau", "Ferrandis Roig", 2200.0, departament);
                em.persist(empleat);
            }
            tx.commit();
        } catch (RuntimeException error) {
            if (tx.isActive()) {
                tx.rollback();
            }
            throw error;
        }
    }
}
```

Fixa't en les tres operacions centrals. `find(Departament.class, 2)` recupera Desenvolupament. El constructor crea l'empleat i rep l'objecte `departament`. `persist(empleat)` indica que l'empleat és nou i l'incorpora al context. En este exemple, Hibernate envia l'`INSERT` quan confirmem la transacció. La comprovació prèvia del NIF permet tornar a executar el programa sense duplicar la fila. Si la transacció falla i encara està activa, el `catch` la revertix.

### Comprovació de la inserció

Dins del `try` del `main`, afig `guardaEmpleat(emf);` després de `comprovaConnexio(emf);`. Executa el programa amb les dades inicials i localitza l'`INSERT`. Els `?` de la sentència són els paràmetres que el controlador JDBC rep per separat.

En un client SQLite, obri `empresa.sqlite` i executa esta consulta. Ha de retornar Pau i el valor `2`.

```sql
SELECT Nom, IdDepartament
FROM Empleats
WHERE NIF = '555555555';
```

## 4. Lectura de l'empleat i del seu departament

Una vegada confirmada la inserció, podem comprovar des de Java que la fila està en SQLite. El mètode següent obri un altre `EntityManager`, busca l'empleat pel seu NIF i mostra el nom del departament. Afig-lo a `Practica.java` i, dins del `try` del `main`, crida `mostraEmpleat(emf);` després de `guardaEmpleat(emf);`.

```java
private static void mostraEmpleat(EntityManagerFactory emf) {
    try (EntityManager em = emf.createEntityManager()) {
        Empleat empleat = em.find(Empleat.class, NIF);
        Departament departament = empleat.getDepartament();
        String nomDepartament = departament == null ? "Sense departament" : departament.getNom();
        System.out.printf("%s treballa a %s%n", empleat.getNom(), nomDepartament);
    }
}
```

La relació del punt 2 porta `fetch = FetchType.LAZY`. Això permet que Hibernate ajorne la lectura del departament fins que en necessitem les dades. Per això consultem el nom abans de tancar el gestor. En executar el programa, busca els `SELECT` i comprova l'eixida:

```text
Pau treballa a Desenvolupament
```

## 5. Actualització d'una relació N:1 amb JPA

Canvia el departament de Pau a Recursos Humans. En esta operació, `find()` recupera un empleat que ja existix i el deixa gestionat pel context. Quan canviem el departament dins de la transacció, Hibernate pot detectar el canvi i actualitzar la clau forana.

1. En `Empleat.java`, afig un mètode `setDepartament(Departament departament)` que assigne el valor a l'atribut.
2. En `Practica.java`, escriu `canviaDepartament(EntityManagerFactory emf)` seguint el patró de transacció de `guardaEmpleat()`. Busca Pau pel NIF i Recursos Humans per l'identificador `1`. Si falta alguna fila, llança una excepció. Si existixen les dues, assigna el departament amb el setter i confirma la transacció.
3. En el `main`, posa `canviaDepartament(emf);` entre `guardaEmpleat(emf);` i `mostraEmpleat(emf);`. En la primera execució del canvi, localitza l'`UPDATE` i comprova que es mostra `Pau treballa a Recursos Humans`.
4. Repetix la consulta SQL del punt 3. Ara la mateixa fila ha de tindre `IdDepartament = 1`.

**Raona.** En la inserció has usat `persist()`. Per què en l'actualització n'hi ha hagut prou amb canviar l'atribut i confirmar la transacció?

## Restauració de les dades inicials

Per repetir la inserció, para el programa i tanca el client SQLite si té oberta la base. Renomena `empresa.sqlite` per guardar la teua còpia de treball. Copia `empresa-inicial.sqlite` al mateix directori i posa a la còpia el nom `empresa.sqlite`. Si ja has completat tots els passos, comenta temporalment la crida a `canviaDepartament(emf);` per observar la inserció i la lectura abans del trasllat.

## Pas a Spring Boot

Quan fem l'API REST, reprendrem el canvi de departament. Spring Boot prepararà la infraestructura de JPA i Spring Data JPA oferirà els repositoris. El servei podrà delimitar la transacció amb `@Transactional`. Hibernate continuarà aplicant el mapatge i guardant el canvi de l'entitat.

Continua amb [JPA i el mapatge de relacions]({% link 2BDARelacionals/3_2JPA.md %}) o consulta l'[annex de configuració]({% link 2BDARelacionals/3AnnexHibernate.md %}).
