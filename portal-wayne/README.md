# Portal Wayne

Portal estático do ecossistema Wayne, publicado em um subdiretório dedicado do site GitHub Pages existente.

## Endereço previsto

`https://wayne-sites.github.io/possivel/portal-wayne/`

O endereço só deve ser tratado como publicado depois que a execução do workflow **Publicar no GitHub Pages** concluir com sucesso e o endereço responder por HTTPS.

## Estrutura

- `index.html`: portal completo, responsivo e sem dependências externas.
- Busca e filtros executados no próprio navegador.
- Não usa banco de dados, API, variáveis de ambiente nem credenciais.

## Publicação

O portal é distribuído junto com o site estático existente pela workflow `.github/workflows/deploy-pages.yml`. O arquivo fica isolado em `portal-wayne/`; a página principal do projeto não é substituída.

## Escopo e transparência

Os status foram escritos a partir da auditoria documental e das evidências de GitHub, Vercel e Supabase obtidas em 05/12/2026. O portal não executa monitoramento contínuo e não afirma uptime sem medição. Antes de promover qualquer endereço a ONLINE, execute um health check HTTP e confirme o fluxo principal do produto.
