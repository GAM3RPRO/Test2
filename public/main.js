// main.js - frontend: list/upload/join games and render simple block levels with Three.js
(async function(){
  const canvas = document.getElementById('c');
  const renderer = new THREE.WebGLRenderer({ canvas, antialias: true });
  const scene = new THREE.Scene();
  scene.background = new THREE.Color(0xadd8e6);
  const camera = new THREE.PerspectiveCamera(60, 2, 0.1, 1000);
  camera.position.set(0, 10, 20);

  const controls = new THREE.OrbitControls(camera, renderer.domElement);
  controls.target.set(0,2,0);
  controls.update();

  const light = new THREE.DirectionalLight(0xffffff, 0.9);
  light.position.set(10, 20, 10);
  scene.add(light);
  scene.add(new THREE.AmbientLight(0xffffff, 0.4));

  // ground
  const ground = new THREE.Mesh(new THREE.BoxGeometry(200,1,200), new THREE.MeshLambertMaterial({ color: 0x808080 }));
  ground.position.set(0,-0.5,0);
  scene.add(ground);

  function resizeRendererToDisplaySize(renderer) {
    const canvas = renderer.domElement;
    const width = canvas.clientWidth;
    const height = canvas.clientHeight;
    const needResize = canvas.width !== width || canvas.height !== height;
    if (needResize) {
      renderer.setSize(width, height, false);
    }
    return needResize;
  }

  function animate() {
    if (resizeRendererToDisplaySize(renderer)) {
      const canvas = renderer.domElement;
      camera.aspect = canvas.clientWidth / canvas.clientHeight;
      camera.updateProjectionMatrix();
    }
    renderer.render(scene, camera);
    requestAnimationFrame(animate);
  }
  requestAnimationFrame(animate);

  // UI interactions
  const gamesListEl = document.getElementById('gamesList');
  const statusEl = document.getElementById('status');
  const uploadEl = document.getElementById('upload');
  const uploadBtn = document.getElementById('uploadBtn');

  let currentGroup = null;

  async function fetchGames(){
    gamesListEl.innerText = 'Loading...';
    const res = await fetch('/api/games');
    const list = await res.json();
    gamesListEl.innerHTML = '';
    if (list.length === 0) gamesListEl.innerText = 'No games uploaded yet.';
    for (let g of list) {
      const d = document.createElement('div');
      d.className = 'gameItem';
      d.innerText = `${g.title} — by ${g.author}`;
      const btn = document.createElement('button');
      btn.innerText = 'Join';
      btn.onclick = () => joinGame(g.id);
      d.appendChild(btn);
      gamesListEl.appendChild(d);
    }
  }

  async function joinGame(id){
    statusEl.innerText = 'Loading game...';
    const res = await fetch(`/api/games/${id}`);
    if (!res.ok) { statusEl.innerText = 'Failed to fetch game'; return; }
    const game = await res.json();
    statusEl.innerText = `Joined: ${game.title}`;
    loadGameIntoScene(game);
  }

  function clearCurrentGroup(){
    if (currentGroup) { scene.remove(currentGroup); }
    currentGroup = new THREE.Group();
    scene.add(currentGroup);
  }

  function loadGameIntoScene(game){
    clearCurrentGroup();
    // spawn camera target
    const spawn = game.spawn || [0,2,5];
    controls.target.set(spawn[0], spawn[1], spawn[2]);
    camera.position.set(spawn[0]+10, spawn[1]+8, spawn[2]+15);
    controls.update();

    for (let p of game.parts){
      const sx = p.size[0] || 1, sy = p.size[1] || 1, sz = p.size[2] || 1;
      const geom = new THREE.BoxGeometry(sx, sy, sz);
      const col = p.color || [200,200,200];
      const mat = new THREE.MeshLambertMaterial({ color: (col[0]<<16) + (col[1]<<8) + col[2] });
      const m = new THREE.Mesh(geom, mat);
      m.position.set((p.pos[0]||0), (p.pos[1]||0)+sy/2, (p.pos[2]||0));
      currentGroup.add(m);
    }
  }

  uploadBtn.onclick = async () => {
    statusEl.innerText = 'Uploading...';
    let data;
    try { data = JSON.parse(uploadEl.value); } catch(e) { statusEl.innerText = 'Invalid JSON'; return; }
    const res = await fetch('/api/games', { method: 'POST', headers: { 'Content-Type':'application/json' }, body: JSON.stringify(data) });
    const r = await res.json();
    if (!r.ok) { statusEl.innerText = 'Error: ' + (r.error || 'unknown'); return; }
    statusEl.innerText = 'Uploaded id: ' + r.id;
    await fetchGames();
  }

  // initial
  fetchGames();

})();
