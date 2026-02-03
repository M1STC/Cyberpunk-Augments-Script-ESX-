const menu     = document.getElementById('menu');
const closeBtn = document.getElementById('closeBtn');
const slots    = document.querySelectorAll('.slot');
const buffUI   = document.getElementById('buff-ui');
const buffIcon = document.getElementById('buff-icon');
const buffName = document.getElementById('buff-name');
const buffTimer= document.getElementById('buff-timer');

let buffInterval;

window.addEventListener('message', e => {
  const data = e.data;
  switch(data.action) {
    case 'showMenu':   menu.classList.remove('hidden'); break;
    case 'hideMenu':   menu.classList.add('hidden');    break;
    case 'initDrag':   /* ox_inventory drags enabled */ break;

    case 'buffEquipped':
      highlightSlot(data.buff);
      showBuffUI(data.buff, data.expiresAt);
      break;
  }
});

closeBtn.addEventListener('click', () => {
  fetch(`https://${GetParentResourceName()}/exit`, { method: 'POST' });
});

document.addEventListener('keydown', e => {
  if (!menu.classList.contains('hidden') && (e.key === 'Escape' || e.key === 'F10')) {
    fetch(`https://${GetParentResourceName()}/exit`, { method: 'POST' });
  }
});

slots.forEach(slot => {
  slot.addEventListener('dragover', ev => {
    ev.preventDefault(); slot.classList.add('over');
  });
  slot.addEventListener('dragleave', () => slot.classList.remove('over'));
  slot.addEventListener('drop', ev => {
    ev.preventDefault(); slot.classList.remove('over');
    fetch(`https://${GetParentResourceName()}/applyBiomod`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json; charset=UTF-8' },
      body: JSON.stringify({ buff: slot.dataset.buff })
    });
  });
});

function highlightSlot(buff) {
  slots.forEach(s => s.classList.toggle('equipped', s.dataset.buff === buff));
}

function showBuffUI(buff, expiresAt) {
  buffIcon.src        = `assets/${buff.toLowerCase()}.png`;
  buffName.innerText  = buff;
  buffUI.classList.remove('hidden');

  function updateTimer() {
    const now = Date.now();
    let sec = Math.floor((expiresAt - now)/1000);
    if (sec <= 0) {
      clearInterval(buffInterval);
      return buffUI.classList.add('hidden');
    }
    const m = Math.floor(sec/60);
    const s = sec%60;
    buffTimer.innerText = `${m}:${s.toString().padStart(2,'0')}`;
  }

  clearInterval(buffInterval);
  updateTimer();
  buffInterval = setInterval(updateTimer, 1000);
}
