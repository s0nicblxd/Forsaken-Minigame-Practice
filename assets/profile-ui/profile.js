(() => {
  'use strict';
  const KEY = 'fmp.profile.v1';
  const nativeBackgrounds = {"entrance": {"name": "Entrance", "image": "assets/profile-ui/native/entrance.png"}, "courtyard": {"name": "Courtyard", "image": "assets/profile-ui/native/courtyard.png"}};

  const defaults = {name:'Player',avatar:'generator',background:'entrance',avatarUpload:'',backgroundUpload:'',showcase:['generator','bloodhook','azure']};
  const el = (tag,cls,text) => {const n=document.createElement(tag);if(cls)n.className=cls;if(text!==undefined)n.textContent=text;return n;};
  const button = (text,fn,cls='fmpAction') => {const b=el('button',cls,text);b.type='button';b.addEventListener('click',fn);return b;};
  const validImage = value => typeof value==='string'&&value.length<1800000&&/^data:image\/(png|jpeg|webp);base64,[A-Za-z0-9+/=]+$/.test(value);
  let api, profile, root, chip;
  function clean(value){
    const p={...defaults,showcase:[...defaults.showcase]};
    if(!value||typeof value!=='object')return p;
    if(typeof value.name==='string')p.name=value.name.trim().slice(0,24)||defaults.name;
    for(const key of ['avatar','background'])if(Object.hasOwn(api.names,value[key]) || (key==='background' && Object.hasOwn(nativeBackgrounds,value[key])))p[key]=value[key];
    for(const key of ['avatarUpload','backgroundUpload'])if(validImage(value[key]))p[key]=value[key];
    if(Array.isArray(value.showcase)&&value.showcase.length===3)p.showcase=value.showcase.map(x=>x===null?null:Object.hasOwn(api.names,x)?x:null);
    return p;
  }
  function save(next){
    try{localStorage.setItem(KEY,JSON.stringify(next));profile=next;refreshChip();return true;}
    catch{notice('Your browser could not save this change. Free some browser storage and try again.');return false;}
  }
  function notice(text){const n=root?.querySelector('.fmpPicker [role="status"]')||root?.querySelector('[role="status"]');if(n)n.textContent=text;}
  const imageFor = (kind,p=profile) => p[kind+'Upload']||(kind==='background' && nativeBackgrounds[p[kind]]?.image)||api.images[p[kind]]||api.images.generator;
  function image(src,alt,cls){const img=el('img',cls);img.src=src;img.alt=alt;return img;}
  function refreshChip(){if(!chip)return;chip.querySelector('img').src=imageFor('avatar');chip.querySelector('strong').textContent=profile.name;chip.querySelector('small').textContent=`${api.total().toLocaleString()} puzzles completed`;}
  function metric(title,value){const n=el('div','fmpMetric');n.append(el('span','',title),el('strong','',value));return n;}
  function render(target){
    root=target;target.replaceChildren();
    const shell=el('div','fmpProfile');
    const identity=el('section','fmpIdentity');identity.setAttribute('aria-label','Profile');
    const banner=image(imageFor('background'),'','fmpBanner');
    const face=button('',()=>picker('avatar'),'fmpAvatarButton');face.setAttribute('aria-label','Change profile picture');face.append(image(imageFor('avatar'),'Your profile picture','fmpAvatar'));
    const title=el('div','fmpIdentityText');title.append(el('h3','',profile.name),el('p','','Minigame Practice'));
    const controls=el('div','fmpIdentityActions');controls.append(button('Edit profile',()=>editor()),button('Background',()=>picker('background')));
    identity.append(banner,face,title,controls);
    const metrics=el('section','fmpMetrics');metrics.setAttribute('aria-label','Your practice stats');
    const practice=Object.values(api.stats.games).reduce((n,g)=>n+(Number(g.practiceMs)||0),0);
    metrics.append(metric('Puzzles completed',api.total().toLocaleString()),metric('Time played',api.duration(api.stats.websiteMs)),metric('Practice time',api.duration(practice)));
    const header=el('div','fmpShowcaseHeader');header.append(el('h3','','Showcase'),el('p','','Your puzzles. Your progress.'));
    const slots=el('div','fmpShowcase');slots.setAttribute('aria-label','Puzzle showcase');
    profile.showcase.forEach((id,index)=>{
      const card=el('article','fmpPuzzleCard');
      if(id){const stats=api.stats.games[id]||{};card.append(image(api.images[id],'','fmpPuzzleImage'),el('h4','',api.names[id]),el('p','fmpPuzzleTotal',`${(stats.completed||0).toLocaleString()} completed`),el('p','fmpPuzzleBest',stats.bestMs==null?'No record yet':`Best: ${(stats.bestMs/1000).toFixed(2)}s`));}
      else{card.append(el('div','fmpEmptySlot','+'),el('h4','','Empty slot'),el('p','','Choose a puzzle to showcase'));}
      const edit=button('Edit slot',()=>picker('showcase',index));edit.setAttribute('aria-label',`Edit showcase slot ${index+1}`);card.append(edit);slots.append(card);
    });
    const status=el('p','fmpStatus');status.setAttribute('role','status');status.setAttribute('aria-live','polite');
    shell.append(identity,metrics,header,slots,el('p','fmpLocalNote','Profile and records are saved on this browser.'),status);target.append(shell);
    refreshChip();
  }
  function panel(title){
    root.querySelector('.fmpPicker')?.remove();
    const panel=el('section','fmpPicker');panel.setAttribute('aria-label',title);panel.tabIndex=-1;
    const header=el('header','fmpPickerHeading');header.append(el('h3','',title),button('Close',()=>{panel.remove();root.querySelector('.fmpAvatarButton')?.focus();}));const status=el('p','fmpStatus');status.setAttribute('role','status');status.setAttribute('aria-live','polite');panel.append(header,status);root.append(panel);panel.focus();return panel;
  }
  function editor(){
    const p=panel('Edit profile'),form=el('form','fmpEditForm'),label=el('label','','Display name'),input=el('input');input.maxLength=24;input.value=profile.name;input.autocomplete='nickname';label.append(input);
    const submit=el('button','fmpAction','Save name');submit.type='submit';form.append(label,submit);form.addEventListener('submit',e=>{e.preventDefault();if(save({...profile,name:input.value.trim().slice(0,24)||'Player'})){render(root);notice('Profile saved.');root.querySelector('.fmpIdentityActions button')?.focus();}});p.append(form);input.focus();
  }
  function picker(kind,index){
    const title=kind==='showcase'?`Showcase slot ${index+1}`:kind==='avatar'?'Profile picture':'Profile background';const p=panel(title);
    if(kind!=='showcase'){
      const upload=el('label','fmpUpload','Upload an image');const file=el('input');file.type='file';file.accept='image/png,image/jpeg,image/webp';file.setAttribute('aria-label',`Upload ${kind==='avatar'?'profile picture':'background'}`);upload.append(file);p.append(upload,el('p','fmpPickerNote','PNG, JPEG or WebP · up to 8 MB · stays on this device'));
      file.addEventListener('change',async()=>{const f=file.files?.[0];if(!f)return;file.disabled=true;try{const data=await normalizeImage(f,kind==='avatar'?240:960);if(!p.isConnected)return;if(save({...profile,[kind+'Upload']:data})){render(root);notice('Image saved.');}}catch(error){notice(error.message);}finally{file.disabled=false;}});
    }
    const grid=el('div','fmpGallery');
    const choices=kind==='background'?{...Object.fromEntries(Object.entries(nativeBackgrounds).map(([id,value])=>[id,value.name])),...api.names}:api.names;
    for(const [id,name]of Object.entries(choices)){
      const selected=kind==='showcase'?profile.showcase[index]===id:profile[kind]===id&&!profile[kind+'Upload'];
      const b=button('',()=>{let next={...profile};if(kind==='showcase'){next.showcase=[...profile.showcase];next.showcase[index]=id;}else{next[kind]=id;next[kind+'Upload']='';}if(save(next)){render(root);notice('Profile saved.');}},'fmpGalleryOption');b.setAttribute('aria-pressed',String(selected));if(kind==='showcase'&&profile.showcase.some((value,i)=>i!==index&&value===id)){b.disabled=true;b.title='Already in your showcase';}b.append(image(nativeBackgrounds[id]?.image||api.images[id],'',''),el('span','',name));grid.append(b);
    }
    p.append(grid);
    if(kind==='showcase')p.append(button('Clear this slot',()=>{const showcase=[...profile.showcase];showcase[index]=null;if(save({...profile,showcase}))render(root);}));
    else p.append(button('Use default',()=>{if(save({...profile,[kind]:defaults[kind],[kind+'Upload']:''}))render(root);}));
  }
  function normalizeImage(file,max){
    return new Promise((resolve,reject)=>{
      if(!['image/png','image/jpeg','image/webp'].includes(file.type))return reject(new Error('Choose a PNG, JPEG or WebP image.'));
      if(file.size>8*1024*1024)return reject(new Error('Choose an image smaller than 8 MB.'));
      const url=URL.createObjectURL(file),img=new Image();
      const done=()=>URL.revokeObjectURL(url);
      img.onerror=()=>{done();reject(new Error('That image could not be opened.'));};
      img.onload=()=>{try{if(!img.naturalWidth||img.naturalWidth*img.naturalHeight>32000000)throw new Error('Choose a smaller image.');const scale=Math.min(1,max/Math.max(img.naturalWidth,img.naturalHeight)),canvas=document.createElement('canvas');canvas.width=Math.max(1,Math.round(img.naturalWidth*scale));canvas.height=Math.max(1,Math.round(img.naturalHeight*scale));canvas.getContext('2d').drawImage(img,0,0,canvas.width,canvas.height);resolve(canvas.toDataURL('image/webp',.82));}catch(error){reject(error);}finally{done();}};img.src=url;
    });
  }
  function settings(target,groups){
    target.replaceChildren();const shell=el('div','fmpSettings'),nav=el('nav','fmpSettingTabs');nav.setAttribute('aria-label','Settings categories');const body=el('div','fmpSettingBody'),search=el('input','fmpSettingSearch');search.type='search';search.placeholder='Search settings…';search.setAttribute('aria-label','Search settings');
    const list=el('div','fmpSettingList');const rows=[];let category=groups[0].name;
    for(const group of groups){for(const node of group.rows)rows.push({group:group.name,node});}
    function show(){list.replaceChildren();const query=search.value.trim().toLowerCase();let count=0;for(const group of groups){const matching=rows.filter(row=>row.group===group.name&&(query?row.node.textContent.toLowerCase().includes(query):group.name===category));if(!matching.length)continue;list.append(el('h3','fmpSettingHeading',group.name));for(const row of matching){list.append(row.node);count++;}}if(!count)list.append(el('p','fmpNoResults','No settings match your search.'));for(const b of nav.children)b.setAttribute('aria-pressed',String(b.textContent===category&&!query));}
    for(const group of groups){const b=button(group.name,()=>{category=group.name;search.value='';show();},'fmpSettingTab');nav.append(b);}
    search.addEventListener('input',show);body.append(search,list);shell.append(nav,body);target.append(shell);show();
  }
  function install(value){
    api=value;
    const close=button('×',()=>api.dialog.dispatchEvent(new Event('cancel',{cancelable:true})),'fmpPanelClose');close.setAttribute('aria-label','Close menu');api.dialog.append(close);
    try{profile=clean(JSON.parse(localStorage.getItem(KEY)));}catch{profile=clean(null);}
    chip=button('',()=>api.open('profile','Profile'),'fmpSelfCard');chip.setAttribute('aria-label','Open your profile');chip.append(image(imageFor('avatar'),'',''),el('span','fmpSelfText'));chip.lastChild.append(el('strong','',profile.name),el('small','',''));api.menu.append(chip);refreshChip();

    addEventListener('storage',e=>{if(e.key===KEY){try{profile=clean(JSON.parse(e.newValue));refreshChip();}catch{}}});
    document.addEventListener('keydown',e=>{const p=root?.querySelector('.fmpPicker');if(e.key==='Escape'&&p?.isConnected){e.preventDefault();e.stopImmediatePropagation();p.remove();root.querySelector('.fmpAvatarButton')?.focus();}},true);
    api.dialog.addEventListener('cancel',e=>{const p=root?.querySelector('.fmpPicker');if(p){e.preventDefault();p.remove();}});
    return {render,settings,refresh:refreshChip};
  }
  window.FMPProfile={install};
})();
