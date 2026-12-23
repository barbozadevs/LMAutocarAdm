// Integração opcional: salvar o formulário do site no painel e continuar abrindo WhatsApp.
(()=>{const form=document.querySelector('#quoteForm');if(!form||!window.LM_CONFIG||!window.supabase)return;
const cfg=window.LM_CONFIG;if(!cfg.SUPABASE_URL||!cfg.SUPABASE_ANON_KEY)return;
const db=window.supabase.createClient(cfg.SUPABASE_URL,cfg.SUPABASE_ANON_KEY);
form.addEventListener('submit',async()=>{const f=new FormData(form);const payload={name:String(f.get('nome')||'').trim(),phone:String(f.get('telefone')||'').trim(),vehicle:String(f.get('veiculo')||'').trim(),service:String(f.get('servico')||'').trim(),message:String(f.get('descricao')||'').trim(),email:String(f.get('email')||'').trim()||null};
if(!payload.name||!payload.phone)return;try{const {error}=await db.from('messages').insert(payload);if(error)console.warn('LM Inbox:',error.message)}catch(e){console.warn('LM Inbox indisponível:',e)}});
})();