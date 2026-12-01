---
title: "3.1. Introducció i pràctica guiada"
parent: "3. Persistència amb JPA i Hibernate"
grand_parent: Persistència en Base de Dades
layout: default
nav_order: 10
---

# 3.1. Introducció i pràctica guiada

## 1. De l'INSERT de JDBC al mapatge d'un objecte

Volem guardar **Vicent Ferrandis Roig** en el departament de Desenvolupament. En els exercicis de JDBC, passaríem a la sentència SQL el NIF, el nom, els cognoms, el salari i l'identificador del departament, que és `2`.

```sql
INSERT INTO Empleats (NIF, Nom, Cognoms, Salari, IdDepartament)
VALUES ('555555555', 'Vicent', 'Ferrandis Roig', 2200.0, 2);
```

En Java, ens interessa que `Empleat.departament` siga una referència a un objecte `Departament`. Així podem preguntar a l'empleat a quin departament pertany i consultar-ne el nom. En la taula `Empleats`, eixa relació és un número en una columna. La diferència entre estes dues maneres de representar les mateixes dades és part del **desfasament objecte-relacional**. També apareix en la direcció contrària. Una província pot tindre una llista de ciutats en Java, mentre que en SQL la llista es recupera buscant les files que apunten a la mateixa província.

### Què fa Hibernate

Una eina de **mapatge objecte-relacional** (ORM) usa la correspondència entre classes i taules per convertir files en objectes i guardar canvis. En el nostre exemple, el mapatge indica tres coses:

- `@Table(name = "Empleats")` relaciona la classe amb la taula.
- `@Id` indica que el NIF identifica cada empleat.
- `@JoinColumn(name = "IdDepartament")` indica en quina columna es guarda l'identificador del departament. `@ManyToOne` expressa que diversos empleats poden apuntar al mateix departament.

**JPA** (*Jakarta Persistence*) definix les anotacions i l'API que usa el programa. **Hibernate ORM** és el motor que implementa eixa API en el projecte. Aplica el mapatge per obtindre l'identificador del departament i executa l'SQL amb el controlador JDBC. El **dialecte** li indica quina forma de SQL pot usar amb cada base de dades.

### Què escrivim en Java

Per treballar amb les entitats, el programa obri un **`EntityManager`**. Este objecte de JPA manté un **context de persistència**, que és el conjunt d'entitats que està gestionant en eixe moment.

En una transacció oberta, l'operació central és esta:

```java
Departament departament = em.find(Departament.class, 2);
Empleat vicent = new Empleat("555555555", "Vicent", "Ferrandis Roig", 2200.0, departament);
em.persist(vicent);
```

`find()` recupera el departament per la clau primària. El constructor crea un objecte Java nou. Amb `persist()` l'incorporem al context perquè es guarde. En confirmar la transacció amb `commit()`, Hibernate sincronitza el canvi i executa l'`INSERT`. En Java hem passat l'objecte `departament` i en SQLite quedarà el valor `2` en la columna `IdDepartament`.

## 2. Executa la pràctica guiada

1. Descarrega i descomprimix el [projecte Maven d'Empleats i Departaments](hibernate-empresa-guiat.zip).
2. Obri en l'IDE la carpeta que conté `pom.xml` i `empresa.sqlite`. Usa un JDK 17 o posterior i importa el projecte com a Maven. La configuració de Hibernate ja està preparada.
3. Executa `ada.empresa.Practica` amb eixa carpeta com a directori de treball. Si tens Maven en la línia d'ordes, pots executar:

   ```bash
   mvn compile exec:java
   ```

En la primera execució, localitza l'`INSERT` en la consola. Els `?` són paràmetres que Hibernate envia a JDBC. Després dels `SELECT` de la lectura has de veure:

```text
Vicent treballa a Desenvolupament
```

### Seguix el codi que acabes d'executar

Obri `src/main/java/ada/empresa/Practica.java`. El `main` crea la fàbrica d'`EntityManager` per a la unitat `empresa`, definida en `persistence.xml`. Després crida els dos mètodes següents. Cada mètode obri el seu propi context.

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

La constant `NIF` val `"555555555"`. El primer `find()` evita inserir el mateix empleat en cada execució. El segon comprova que existix el departament que assignarem. Si la transacció falla i encara està activa, `rollback()` revertix els canvis. El bloc `try` tanca l'`EntityManager` quan acaba.

En el mètode de lectura obrim un altre `EntityManager`. Així podem comprovar que Vicent es recupera de la base de dades després de confirmar la inserció.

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

La relació usa `LAZY`. Hibernate pot ajornar la lectura del departament fins que consultem el seu nom. Per això fem la consulta dins del bloc que manté obert l'`EntityManager`.

## 3. Canvia Vicent de departament

Fes els canvis en la carpeta que has descomprimit.

1. En `src/main/java/ada/empresa/Empleat.java`, afig al final de la classe un mètode `setDepartament(Departament departament)` que assigne el valor a l'atribut.
2. En `src/main/java/ada/empresa/Practica.java`, afig un mètode `canviaDepartament(EntityManagerFactory emf)`. Reutilitza el patró de transacció de `guardaEmpleat()`. Recupera Vicent amb `find()`, recupera Recursos Humans amb l'identificador `1` i canvia l'atribut amb el setter. Si alguna fila falta, llança una excepció. Si les dues existixen, confirma la transacció.
3. En el `main`, crida el nou mètode **entre** `guardaEmpleat(emf)` i `mostraEmpleat(emf)`. Torna a executar el programa. Ara ha d'aparéixer un `UPDATE` i el missatge `Vicent treballa a Recursos Humans`.
4. Comprova amb un client SQLite que esta consulta retorna `Vicent` i el valor `1` en `IdDepartament`.

   ```sql
   SELECT Nom, IdDepartament
   FROM Empleats
   WHERE NIF = '555555555';
   ```

**Raona.** Quina instrucció Java ha canviat la clau forana? Per què Hibernate genera un `UPDATE` quan es confirma la transacció, encara que en el mètode nou no cridem `persist()`?

### Quan passem a Spring Boot

Reprendrem el canvi de departament quan fem l'API REST. Ara obrim l'`EntityManager` i delimitem la transacció en el nostre codi. En Spring, el servei podrà usar repositoris i delimitar la transacció amb `@Transactional`. En els dos casos, Hibernate aplica el mateix mapatge i guarda el canvi de l'entitat gestionada.

Continua amb [JPA i el mapatge de relacions]({% link 2BDARelacionals/3_2JPA.md %}) o consulta l'[annex de configuració]({% link 2BDARelacionals/3AnnexHibernate.md %}).
