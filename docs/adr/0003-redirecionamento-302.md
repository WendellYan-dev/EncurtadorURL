# Redirecionamento com 302

O material de estudo usa `301`, mas os links podem ser desativados e expirar. Com o `301`, o navegador guarda o destino e continua abrindo um link que já saiu do ar, sem que o servidor possa corrigir. Usamos `302` com `Cache-Control: no-store`, e todo acesso passa pelo servidor.

## Consequências

- O servidor recebe mais requisições do que receberia com o `301`.
