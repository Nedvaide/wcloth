const app     = document.getElementById('app');
const itemsEl = document.getElementById('itemsList');
const previewLabel = document.getElementById('previewLabel');
const previewInfo  = document.getElementById('previewInfo');
const btnClose = document.getElementById('btnClose');
const btnTry   = document.getElementById('btnTry');
const btnBuy   = document.getElementById('btnBuy');

let currentItems = [];
let currentItem  = null;

function post(name, data){
  const resName = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'warni_clothes';
  fetch(`https://${resName}/${name}`, {
    method:'POST',
    headers:{'Content-Type':'application/json; charset=UTF-8'},
    body:JSON.stringify(data || {})
  }).catch(()=>{});
}

function renderList(){
  itemsEl.innerHTML = '';
  currentItems.forEach((it, idx) => {
    const li = document.createElement('li');
    li.className = 'item-row';
    li.dataset.index = idx;

    const left = document.createElement('div');
    left.className = 'item-label';
    left.textContent = it.label;

    const mid = document.createElement('div');
    mid.className = 'item-meta';
    mid.textContent = `${it.category} • ${it.gender === 'm' ? 'Homme' : it.gender === 'f' ? 'Femme' : 'Unisexe'}`;

    const right = document.createElement('div');
    right.className = 'item-price';
    right.textContent = it.price + ' $';

    li.appendChild(left);
    li.appendChild(mid);
    li.appendChild(right);

    li.addEventListener('click', () => selectItem(idx));
    itemsEl.appendChild(li);
  });
}

function selectItem(idx){
  currentItem = currentItems[idx] || null;

  document.querySelectorAll('.item-row').forEach((el,i) => {
    if (i === idx) el.classList.add('active');
    else el.classList.remove('active');
  });

  if (!currentItem){
    previewLabel.textContent = 'Sélectionne un article';
    previewInfo.textContent  = '';
    btnTry.disabled = true;
    btnBuy.disabled = true;
    return;
  }

  previewLabel.textContent = currentItem.label;
  previewInfo.textContent  = `Catégorie: ${currentItem.category} • Prix: ${currentItem.price} $`;
  btnTry.disabled = false;
  btnBuy.disabled = false;
}

// BTN
btnClose.addEventListener('click', () => {
  post('closeShop', {});
});
btnTry.addEventListener('click', () => {
  if (!currentItem) return;
  post('previewCloth', {
    component: currentItem.component,
    drawable:  currentItem.drawable,
    texture:   currentItem.texture,
    palette:   currentItem.palette,
    gender:    currentItem.gender,
    category:  currentItem.category,
    label:     currentItem.label
  });
});
btnBuy.addEventListener('click', () => {
  if (!currentItem) return;
  post('buyCloth', { articleId: currentItem.article_id });
});

// NUI MSG
window.addEventListener('message', (e) => {
  const m = e.data || {};
  if (m.action === 'openShop'){
    currentItems = m.items || [];
    currentItem  = null;
    app.classList.remove('hidden');
    renderList();
    previewLabel.textContent = 'Sélectionne un article';
    previewInfo.textContent  = '';
    btnTry.disabled = true;
    btnBuy.disabled = true;
  }
});

// Callbacks NUI côté client
// closeShop, buyCloth, previewCloth
