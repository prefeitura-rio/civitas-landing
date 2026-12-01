# AGENTS.md — civitas-landing

Site institucional do CIVITAS em <https://civitas.rio>: HTML, CSS e JS estáticos,
sem build nem `package.json`, servidos pelo `nginxinc/nginx-unprivileged` na porta
8080 com `nginx/nginx.conf`.

## Estrutura

- Páginas: `index.html`, `lgpd.html`, `programa-civitas-pesquisa.html`, `styles.html`.
- Ativos: `css/`, `fonts/`, `images/`, `js/`, `favicon.ico`; documentos oficiais em PDF
  em `links/` (não altere esses PDFs sem pedido explícito).
- `Dockerfile`: copia `nginx/nginx.conf`, as páginas e os diretórios acima. Arquivo novo
  servido pelo site precisa entrar também no `COPY` do `Dockerfile`.
- `k8s/kustomization.yaml`: Kustomize com `helmCharts` (`base-chart` de
  `oci://us-west1-docker.pkg.dev/rj-iplanrio-dia/charts`), namespace `landing-page`,
  imagem `ghcr.io/prefeitura-rio/civitas-landing:prod`. Quem aplica é a Application
  `landing-page` do Argo CD do cluster `civitas`; o Image Updater troca o digest.

## Deploy

- `main` é produção, sem staging à frente. O push na `main` que muda um caminho do
  filtro `paths` de `.github/workflows/deploy.yaml` publica a imagem `:prod`.
- Mantenha o filtro `paths` dos workflows de deploy igual ao que o `Dockerfile` copia
  (e a `k8s/**`).
- `deploy-staging.yaml` observa a branch `staging`, que hoje não existe no remoto.
- Faça a menor mudança possível, reversível por `git revert` do merge.

## Prova local (sem Docker)

1. Manifests (helm 3 no `PATH`; o registro do chart é público):

   ```bash
   kubectl kustomize --enable-helm k8s > /tmp/civitas-landing.yaml
   rm -rf k8s/charts   # o kustomize baixa o chart aqui; não commite
   ```

2. Páginas e ativos: sirva a raiz do clone e confira `200` em cada página e em cada
   recurso que ela referencia:

   ```bash
   python3 -m http.server 8080
   curl -s -o /dev/null -w '%{http_code}\n' http://localhost:8080/index.html
   ```

3. Confira que todo arquivo servido está no `COPY` do `Dockerfile` e no filtro `paths`
   dos workflows de deploy.

## CI

O check `sast` (`prefeitura-rio/actions/sast@master`: opengrep, grype e checkov) roda
no PR e no push da `main`. Os achados aparecem no resumo do run; não acrescente achado
novo. Para conferir localmente, rode o `checkov -d .` e o `opengrep scan --config p/default`
antes e depois da mudança e compare.

## Regras

- Conventional Commits (`feat`, `fix`, `docs`, `chore`…).
- Nunca commite segredo nem dado pessoal; o repositório não tem segredo nem login.
