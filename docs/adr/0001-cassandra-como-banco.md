# Cassandra como banco de dados

O sistema será pequeno no início, e um banco relacional o atenderia. Mesmo assim, escolhemos o Cassandra: o projeto é também um estudo de uma stack nova, o acesso principal é uma busca simples por chave (código → URL de destino) e o banco escala horizontalmente até o cenário estudado, de 100 milhões de URLs por dia.

## Opções consideradas

- **MySQL 8**: o diagrama feito no MySQL Workbench seria o próprio banco, com chaves estrangeiras e unicidade garantidas por ele.
- **PostgreSQL**: já conhecido, atenderia bem o volume inicial.

## Consequências

- Não há chave estrangeira, `JOIN`, auto incremento nem restrição `UNIQUE`. A aplicação passa a cuidar da unicidade e da geração de IDs.
- As tabelas são desenhadas a partir das consultas, e um mesmo dado pode se repetir em mais de uma tabela.
