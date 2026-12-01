# Pràctica guiada de Hibernate pas a pas

### 1.- Obri el projecte i prova la connexió

- Descomprimix `hibernate-empresa-guiat.zip`. Obri el `pom.xml` en IntelliJ com a projecte Maven amb un JDK 17 o posterior.
- Obri `src/main/java/ada/empresa/Practica.java` i executa el `main` amb el triangle verd. El directori de treball ha de ser la carpeta on estan el `pom.xml` i `empresa.sqlite`.
- Comprova que apareix `Connexió correcta. Empleats: 6`. La plantilla només compta les files inicials.

### 2.- Prepara la inserció

En `Practica.java`, afig este import damunt de la classe:

```java
import jakarta.persistence.EntityTransaction;
```

Dins de la classe `Practica`, damunt del `main`, declara el NIF de Vicent:

```java
private static final String NIF = "555555555";
```

### 3.- Guarda Vicent

Afig este mètode dins de la classe `Practica`, fora del `main` i dels altres mètodes. Busca el departament `2`, que és Desenvolupament, i guarda Vicent si el NIF encara no existix.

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

                Empleat empleat = new Empleat(NIF, "Vicent", "Ferrandis Roig", 2200.0, departament);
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

En el `try` del `main`, deixa les crides en este orde:

```java
comprovaConnexio(emf);
guardaEmpleat(emf);
```

Executa el programa. Si Vicent encara no estava guardat, voràs l'`INSERT`.

### 4.- Recupera Vicent

Afig este mètode al costat de `guardaEmpleat()`. Obri un altre `EntityManager` per llegir la fila que hem guardat.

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

En el `try` del `main`, afig la crida després de guardar-lo:

```java
comprovaConnexio(emf);
guardaEmpleat(emf);
mostraEmpleat(emf);
```

Executa el programa i comprova que apareix `Vicent treballa a Desenvolupament`.

### 5.- Afig el setter del departament

En `src/main/java/ada/empresa/Empleat.java`, afig este mètode dins de la classe:

```java
public void setDepartament(Departament departament) {
    this.departament = departament;
}
```

### 6.- Canvia Vicent de departament

Torna a `Practica.java` i afig este mètode fora dels altres mètodes. Busca Vicent i Recursos Humans, que té l'identificador `1`. Quan confirmes la transacció, Hibernate guarda el canvi de l'empleat gestionat.

```java
private static void canviaDepartament(EntityManagerFactory emf) {
    try (EntityManager em = emf.createEntityManager()) {
        EntityTransaction tx = em.getTransaction();
        tx.begin();
        try {
            Empleat empleat = em.find(Empleat.class, NIF);
            Departament departament = em.find(Departament.class, 1);
            if (empleat == null || departament == null) {
                throw new IllegalStateException("Falta Vicent o el departament de Recursos Humans");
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

En el `try` del `main`, posa la crida entre la inserció i la lectura:

```java
comprovaConnexio(emf);
guardaEmpleat(emf);
canviaDepartament(emf);
mostraEmpleat(emf);
```

Executa el programa. Si Vicent estava en Desenvolupament, voràs l'`UPDATE`. La lectura final ha de mostrar `Vicent treballa a Recursos Humans`.

### 7.- Comprova el resultat en SQLite

Obri `empresa.sqlite` amb el client que uses per a SQLite i executa:

```sql
SELECT Nom, IdDepartament
FROM Empleats
WHERE NIF = '555555555';
```

Ha d'aparéixer una sola fila amb `Vicent` i `IdDepartament = 1`.

### 8.- Recupera les dades inicials si vols repetir

Para el programa i tanca la connexió del client SQLite. Canvia el nom de la base de treball `empresa.sqlite`. Fes una còpia d'`empresa-inicial.sqlite` i posa a la còpia el nom `empresa.sqlite`. Si vols observar la inserció abans del trasllat, comenta temporalment la crida a `canviaDepartament(emf);`.
