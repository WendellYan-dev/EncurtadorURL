# Código gerado por contador, com ofuscação

O Cassandra não tem autoincremento, e cortar um hash geraria colisões. Por isso o ID vem de um contador no Redis (`INCR`), passa por uma conta reversível que o embaralha e é escrito em base 62, sempre com 7 caracteres. A gravação usa `IF NOT EXISTS`, para que um ID repetido nunca sobrescreva um link.

## Opções consideradas

- **Hash da URL cortado**: com 7 caracteres em base 62, a chance de colisão chega a 50% com cerca de 2,2 milhões de links.
- **Código aleatório com `IF NOT EXISTS`**: mais simples e sem Redis, mas não exercita a solução estudada.
- **HashId**: no teste com a configuração padrão, chegou a 9 caracteres para o ID 365 bilhões, contra 7 da opção escolhida.

## Consequências

- O Redis guarda um dado que não pode ser descartado. A chave do contador precisa de persistência e não pode ser removida por falta de memória.
- A ofuscação evita códigos em sequência, mas não é um mecanismo de segurança.
- Sem o Redis, não é possível criar links.
