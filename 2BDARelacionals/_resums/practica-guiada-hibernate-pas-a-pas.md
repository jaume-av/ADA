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
