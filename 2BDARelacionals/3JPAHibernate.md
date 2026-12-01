---
title: "3. Persistència amb JPA i Hibernate"
parent: Persistència en Base de Dades
layout: default
nav_order: 40
has_children: true
---

# 3. Persistència amb JPA i Hibernate

En el [tema de JDBC]({% link 2BDARelacionals/2JDBC.md %}) preparàvem l'SQL i convertíem les files del `ResultSet` en dades Java. Ara aprendrem a descriure la correspondència entre objectes i taules amb **JPA**. En els projectes del tema, **Hibernate** aplica eixe mapatge i executa l'SQL a través de JDBC.

- [3.1. Introducció i pràctica guiada]({% link 2BDARelacionals/3_1IntroduccioHibernate.md %}). Comença ací. Amb un projecte configurat, consulta un empleat existent, dona’n d’alta un de nou i canvia’l de departament.
- [3.2. JPA i mapatge de relacions]({% link 2BDARelacionals/3_2JPA.md %}). Estudia les entitats, el context de persistència, les transaccions, JPQL i les relacions. És el bloc de JPA que es treballa per a l'examen.
- [3.3. Exercici de JPA. Ciutats i franquícies]({% link 2BDARelacionals/3_3ExerciciCiutatsJPA.md %}). Crea les entitats i comprova els quatre tipus de relació sobre les taules d'una altra base de dades.
- [Annex. Configuració de Hibernate amb SQLite]({% link 2BDARelacionals/3AnnexHibernate.md %}). Consulta com es prepara el projecte i què significa cada opció de configuració.
