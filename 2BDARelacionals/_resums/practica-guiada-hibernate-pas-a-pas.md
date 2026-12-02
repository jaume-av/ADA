# Pràctica guiada de Hibernate pas a pas

## 1.- Posada en marxa del projecte

- Descomprimix `hibernate-empresa-guiat.zip`. Obri el `pom.xml` en IntelliJ com a projecte Maven amb un JDK 17 o posterior.
- Obri `src/main/java/ada/empresa/Practica.java` i executa el `main` amb el triangle verd. El directori de treball ha de ser la carpeta on estan el `pom.xml` i `empresa.sqlite`.
- Comprova que apareix `Connexió correcta. Empleats: 6`. La plantilla només compta les files inicials.

## 2.- Mapatge d’Empleat i Departament

En `src/main/java/ada/empresa/Empleat.java`, localitza el camp que representa el departament:

```java
@ManyToOne(fetch = FetchType.LAZY)
@JoinColumn(name = "IdDepartament")
private Departament departament;
```

`@ManyToOne` indica que diversos empleats poden pertànyer al mateix departament. `@JoinColumn` indica que l'identificador es guarda en `Empleats.IdDepartament`. Jaume Valls està associat al departament `2`. Busca'n el nom en les dades inicials.

## 3.- Lectura d’un empleat i del seu departament

En `Practica.java`, afig este mètode dins de la classe:

```java
private static void mostraEmpleat(EntityManagerFactory emf, String nif) {
    try (EntityManager em = emf.createEntityManager()) {
        Empleat empleat = em.find(Empleat.class, nif);
        if (empleat == null) {
            System.out.printf("No hi ha cap empleat amb el NIF %s%n", nif);
            return;
        }

        Departament departament = empleat.getDepartament();
        String nomDepartament = departament == null ? "Sense departament" : departament.getNom();
        System.out.printf("%s treballa a %s%n", empleat.getNom(), nomDepartament);
    }
}
```

Afig `mostraEmpleat(emf, "333333333");` en el `try` del `main`, després de `comprovaConnexio(emf);`. Executa el programa i comprova que apareix `Jaume treballa a Desenvolupament`.

## 4.- Inserció d’un empleat

En `Practica.java`, afig este import damunt de la classe:

```java
import jakarta.persistence.EntityTransaction;
```

Afig este mètode dins de la classe `Practica`, fora del `main` i dels altres mètodes. Busca el departament `2`, que és Desenvolupament, i guarda Pepe si el NIF encara no existix.

```java
private static void guardaEmpleat(EntityManagerFactory emf, String nif) {
    try (EntityManager em = emf.createEntityManager()) {
        EntityTransaction tx = em.getTransaction();
        tx.begin();
        try {
            if (em.find(Empleat.class, nif) == null) {
                Departament departament = em.find(Departament.class, 2);
                if (departament == null) {
                    throw new IllegalStateException("Falta el departament amb identificador 2");
                }

                Empleat empleat = new Empleat(nif, "Pepe", "Aragó", 2200.0, departament);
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

En el `try` del `main`, declara `nifPepe` just després de la consulta de Jaume i passa'l a `guardaEmpleat()`. El mètode rep eixe valor en el paràmetre `nif`. El bloc queda així:

```java
comprovaConnexio(emf);
mostraEmpleat(emf, "333333333");
String nifPepe = "555555555";
guardaEmpleat(emf, nifPepe);
```

Executa el programa. Si Pepe encara no estava guardat, voràs l'`INSERT`.

### Comprovació en SQLite

Obri `empresa.sqlite` amb el client que uses per a SQLite i executa:

```sql
SELECT Nom, Cognoms, IdDepartament
FROM Empleats
WHERE NIF = '555555555';
```

Ha d'aparéixer una sola fila amb `Pepe`, `Aragó` i `IdDepartament = 2`.

## 5.- Actualització d’una relació N:1 amb JPA

En `src/main/java/ada/empresa/Empleat.java`, afig este mètode dins de la classe:

```java
public void setDepartament(Departament departament) {
    this.departament = departament;
}
```

Torna a `Practica.java` i afig este mètode fora dels altres mètodes. Busca Pepe Aragó i Recursos Humans, que té l'identificador `1`. Quan confirmes la transacció, Hibernate guarda el canvi de l'empleat gestionat.

```java
private static void canviaDepartament(EntityManagerFactory emf, String nif) {
    try (EntityManager em = emf.createEntityManager()) {
        EntityTransaction tx = em.getTransaction();
        tx.begin();
        try {
            Empleat empleat = em.find(Empleat.class, nif);
            Departament departament = em.find(Departament.class, 1);
            if (empleat == null || departament == null) {
                throw new IllegalStateException("Falta Pepe Aragó o el departament de Recursos Humans");
            }

            empleat.setDepartament(departament);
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

En el `try` del `main`, deixa la declaració i les crides en este orde:

```java
comprovaConnexio(emf);
mostraEmpleat(emf, "333333333");
String nifPepe = "555555555";
guardaEmpleat(emf, nifPepe);
canviaDepartament(emf, nifPepe);
mostraEmpleat(emf, nifPepe);
```

Executa el programa. Si Pepe estava en Desenvolupament, voràs l'`UPDATE`. La lectura final ha de mostrar `Pepe treballa a Recursos Humans`.

### Comprovació en SQLite

Obri `empresa.sqlite` amb el client que uses per a SQLite i executa:

```sql
SELECT Nom, Cognoms, IdDepartament
FROM Empleats
WHERE NIF = '555555555';
```

Ha d'aparéixer una sola fila amb `Pepe`, `Aragó` i `IdDepartament = 1`.

## Restauració de les dades inicials

Para el programa i tanca la connexió del client SQLite. Canvia el nom de la base de treball `empresa.sqlite`. Fes una còpia d'`empresa-inicial.sqlite` i posa a la còpia el nom `empresa.sqlite`.

## 6. Exercicis d'ampliació

Partix de la pràctica guiada acabada. Fes cada exercici en una còpia del projecte i recupera les dades inicials abans de començar. Pots canviar les crides del `main` i adaptar els mètodes que ja tens.

### Consulta d'altres empleats

Deixa en el `main` la prova de connexió i dues crides a `mostraEmpleat()`. La primera ha de buscar **Marta Soler** i la segona, **Sergi Navarro**. Busca els seus NIF en la taula `Empleats`. Abans d'executar el programa, consulta a quin departament pertany cadascun.

**Comprovació.** La consola ha de mostrar `Marta treballa a Desenvolupament` i `Sergi treballa a Comptabilitat`.

**Solució. Línies modificades en `Practica.java`.** Dins del `try` del `main`, conserva `comprovaConnexio(emf);` i substituïx les línies següents per les dues consultes. Això lleva la consulta de Jaume, la declaració de `nifPepe` i les tres crides de Pepe.

```java
comprovaConnexio(emf);
mostraEmpleat(emf, "987654321");
mostraEmpleat(emf, "444444444");
```

### Canvi de departament amb destinació variable

En el guiat, `canviaDepartament()` busca Recursos Humans amb `em.find(Departament.class, 1)`. Afig un paràmetre `int idDepartament` al mateix mètode i usa'l en el lloc del `1`. Així podràs indicar el departament de destinació des del `main`.

En el `main`, lleva les crides d'alta i canvi de Pepe. Consulta **Jaume Valls**, trasllada'l a **Comptabilitat** i torna'l a consultar.

**Comprovació.** Jaume ha d'aparéixer primer en Desenvolupament i després en Comptabilitat. En SQLite, el seu `IdDepartament` ha de passar de `2` a `3`.

**Solució. Línies modificades en `Practica.java`.** En `canviaDepartament()`, substituïx la signatura i la línia que busca el departament. El codi de la transacció es conserva.

```diff
-private static void canviaDepartament(EntityManagerFactory emf, String nif) {
+private static void canviaDepartament(EntityManagerFactory emf, String nif, int idDepartament) {
-            Departament departament = em.find(Departament.class, 1);
+            Departament departament = em.find(Departament.class, idDepartament);
```

Dins del `try` del `main`, substituïx el bloc per este. `333333333` és el NIF de Jaume i `3` és l'identificador de Comptabilitat.

```java
comprovaConnexio(emf);
String nifJaume = "333333333";
mostraEmpleat(emf, nifJaume);
canviaDepartament(emf, nifJaume, 3);
mostraEmpleat(emf, nifJaume);
```

### Canvi de nom d'un atribut Java

En `Departament.java`, renombra l'atribut `nom` a `nomDepartament`. Modifica el cos de `getNom()` perquè retorne l'atribut renombrat. Conserva el nom del mètode i l'anotació `@Column(name = "NomDepartament")`.

En el `main`, deixa la prova de connexió i la consulta de **Marta Soler**. Executa el programa.

**Comprovació.** La consola ha de continuar mostrant `Marta treballa a Desenvolupament`. L'anotació `@Column` indica a Hibernate que el nom es llig de la columna `NomDepartament`, encara que hàgem renombrat el camp Java.

**Solució. Línies modificades en `Departament.java`.**

```diff
 @Column(name = "NomDepartament", nullable = false, length = 100)
-private String nom;
+private String nomDepartament;

 public String getNom() {
-    return nom;
+    return nomDepartament;
 }
```

**Línies modificades en `Practica.java`.** Dins del `try` del `main`, conserva la prova de connexió i substituïx les altres línies per la consulta de Marta.

```java
comprovaConnexio(emf);
mostraEmpleat(emf, "987654321");
```
