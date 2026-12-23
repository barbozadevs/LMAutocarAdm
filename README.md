# LM AutoCar — Control Center

Painel administrativo separado do site institucional. Inclui login Supabase, perfis de administrador/funcionário, permissões por área, financeiro, serviços, clientes e caixa de mensagens.

## O que já está preparado
- Arquivos do painel (`index.html`, `style.css` e `app.js`) ficam diretamente na raiz do repositório, sem pasta adicional.
- `schema.sql`: estrutura do banco e políticas RLS (controle de acesso no banco).
- Arquivos de integração do site: integração opcional do formulário atual do site para registrar mensagens no painel.

## Configuração necessária (uma vez)
1. Crie um projeto no Supabase.
2. Abra SQL Editor e execute todo o arquivo `supabase/schema.sql`.
3. No Authentication → Users, crie seu usuário administrador com e-mail e senha.
4. Copie o UUID desse usuário. No SQL Editor, execute o INSERT de perfil no final do schema, preenchendo UUID, nome e e-mail reais (as linhas estão comentadas como modelo).
5. Em Project Settings → API, copie Project URL e a chave publishable (ou anon legada).
6. Edite `config.js` e preencha as duas informações. Faça o mesmo para `integracao-site/config.example.js` se quiser receber mensagens do site.
7. Publique a pasta `admin` em uma hospedagem estática. O painel ficará disponível na URL raiz do repositório/domínio publicado.
8. No Supabase Authentication → URL Configuration, adicione a URL de publicação em Site URL e Redirect URLs.
9. Para funcionário: crie primeiro o usuário em Authentication → Users → Add user. Depois copie o UUID e use Equipe e acessos no painel para atribuir as permissões. O funcionário entra com o e-mail e senha definidos no Supabase.

## Permissões
`view_dashboard`, `view_finance`, `view_services`, `view_messages`, `view_clients`, `manage_users`.
Administrador (`role=admin`) tem acesso total. Funcionários só veem as áreas concedidas. As regras RLS também protegem as tabelas no banco; esconder uma tela não é a única proteção.

## Conectar o formulário do site
O formulário atual da LM AutoCar abre o WhatsApp. Para também gravar cada pedido no painel:
- Siga `integracao-site/README-INTEGRACAO.txt`.
- Copie `integracao-site/config.example.js` para `config.js` na raiz do site e preencha com as mesmas credenciais públicas.
- Adicione os dois scripts e `lm-inbox.js` conforme indicado.
- O site continuará abrindo o WhatsApp; o envio ao banco acontece em paralelo.

## Segurança importante
- Nunca publique `service_role` ou segredo privado no navegador/GitHub.
- A chave publishable/anon pode estar no front-end porque as políticas RLS controlam o acesso.
- Ative confirmação de e-mail e use senhas fortes.
- Faça backup periódico do projeto Supabase.
- Os valores e registros começam vazios: não há importação automática de gastos ou conversas antigas.
- O painel não movimenta dinheiro nem envia mensagens; ele registra e organiza informações.

## Limites desta primeira versão
A base já tem autenticação, permissões e cadastros funcionais. Recursos como anexos de fotos, notificações em tempo real, edição avançada, exportação CSV/PDF e integração automática com WhatsApp Business podem ser adicionados depois.
