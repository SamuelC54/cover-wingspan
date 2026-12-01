import * as THREE from 'three';
import { OrbitControls } from 'three/examples/jsm/controls/OrbitControls.js';
import { STLLoader } from 'three/examples/jsm/loaders/STLLoader.js';

// Imported through Vite so each built file gets a content hash in its name:
// when a model changes, its address changes, and browsers can't show a stale cached copy.
import baseUrl from '../../models/original/base.stl?url';
import housingUrl from '../../models/original/housing.stl?url';
import coverUrl from '../../models/generated/cover.stl?url';
import handleUrl from '../../models/generated/handle.stl?url';
import testRingUrl from '../../models/generated/test_ring.stl?url';

// All placement numbers are in millimetres, in the STL convention (Z up).
// They mirror the values in ../../cad/wingspan_spinner_cover.scad.
const BASE_H = 8 + 2; // base piece height + 2 mm gap: housing bottom sits this far above the base's bottom
const COVER_TOP = 55 + 0.2 + 2; // housing height + top gap + wall, relative to the housing's bottom
const HANDLE_H = 14;

interface Part {
  name: string;
  url: string;
  color: number;
  /** Moves the raw STL so its axis is at the origin (applied to the geometry). */
  centre: [number, number, number];
  /** Flip upside down (the cover and handle are exported in their print orientation, top face down). */
  flip?: boolean;
  /** Assembled position along Z. */
  z: number;
  /** Extra lift along Z when fully exploded. */
  explode: number;
  /** Only loaded and listed when the address has ?debug. */
  debugOnly?: boolean;
  /** Start hidden (default: shown). */
  hidden?: boolean;
}

// Add ?debug to the address to get extra parts in the list
const debug = new URLSearchParams(location.search).has('debug');

const allParts: Part[] = [
  { name: 'Base', url: baseUrl, color: 0x6b7280, centre: [-435.2, -128, 0], z: 0, explode: 0 },
  { name: 'Housing', url: housingUrl, color: 0x3fa796, centre: [-128, -128, 0], z: BASE_H, explode: 45 },
  // exported top-down (its flat top on the bed), so it is flipped and hung from its top face
  { name: 'Cover', url: coverUrl, color: 0x4a86d4, centre: [0, 0, 0], flip: true, z: BASE_H + COVER_TOP, explode: 130 },
  {
    name: 'Handle',
    url: handleUrl,
    color: 0xe0863a,
    centre: [0, 0, 0],
    flip: true,
    // printed grip-down with its base at z = HANDLE_H; flipped, that base must land on the cover's top
    z: BASE_H + COVER_TOP + HANDLE_H,
    explode: 165,
  },
  // Clearance test ring: sits where the cover's lower edge goes, so it starts hidden. Only with ?debug.
  {
    debugOnly: true,
    name: 'Test ring',
    url: testRingUrl,
    color: 0xd9c543,
    centre: [0, 0, 0],
    z: 0,
    explode: 0,
    hidden: true,
  },
];
const parts = allParts.filter((part) => debug || !part.debugOnly);

const canvas = document.querySelector<HTMLCanvasElement>('#app')!;
const renderer = new THREE.WebGLRenderer({ canvas, antialias: true });
renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2));

const scene = new THREE.Scene();
scene.background = new THREE.Color(0x1d2026);

const camera = new THREE.PerspectiveCamera(40, 1, 1, 5000);
camera.position.set(260, 190, 260);

const controls = new OrbitControls(camera, canvas);
controls.target.set(0, 35, 0);
controls.enableDamping = true;

scene.add(new THREE.HemisphereLight(0xffffff, 0x30343c, 1.6));
const sun = new THREE.DirectionalLight(0xffffff, 2);
sun.position.set(150, 300, 200);
scene.add(sun);

const grid = new THREE.GridHelper(400, 20, 0x4b5563, 0x2f343d);
scene.add(grid);

// STL files are Z-up, three.js is Y-up: everything goes into one rotated group.
const assembly = new THREE.Group();
assembly.rotation.x = -Math.PI / 2;
scene.add(assembly);

const meshes = new Map<string, THREE.Mesh<THREE.BufferGeometry, THREE.MeshStandardMaterial>>();
const loader = new STLLoader();
const statusEl = document.querySelector<HTMLDivElement>('#status')!;
const partsEl = document.querySelector<HTMLDivElement>('#parts')!;
const explodeEl = document.querySelector<HTMLInputElement>('#explode')!;
const seeThroughEl = document.querySelector<HTMLInputElement>('#seeThrough')!;

function applyExplode(): void {
  const t = Number(explodeEl.value);
  for (const part of parts) {
    const mesh = meshes.get(part.name);
    if (mesh) mesh.position.z = part.z + t * part.explode;
  }
}

function applySeeThrough(): void {
  const cover = meshes.get('Cover');
  if (!cover) return;
  cover.material.transparent = seeThroughEl.checked;
  cover.material.opacity = seeThroughEl.checked ? 0.35 : 1;
  cover.material.depthWrite = !seeThroughEl.checked;
  cover.material.needsUpdate = true;
}

function addToggle(part: Part, mesh: THREE.Mesh): void {
  const label = document.createElement('label');
  const box = document.createElement('input');
  box.type = 'checkbox';
  box.checked = mesh.visible;
  box.addEventListener('change', () => (mesh.visible = box.checked));
  const swatch = document.createElement('span');
  swatch.className = 'swatch';
  swatch.style.background = `#${part.color.toString(16).padStart(6, '0')}`;
  label.append(box, swatch, part.name);
  partsEl.append(label);
}

async function loadPart(part: Part): Promise<void> {
  const geometry = await loader.loadAsync(part.url);
  geometry.translate(...part.centre);
  if (part.flip) geometry.rotateX(Math.PI);
  const material = new THREE.MeshStandardMaterial({
    color: part.color,
    roughness: 0.6,
    metalness: 0.05,
    side: THREE.DoubleSide,
  });
  const mesh = new THREE.Mesh(geometry, material);
  mesh.renderOrder = part.name === 'Cover' ? 1 : 0; // draw the see-through cover last
  mesh.visible = !part.hidden;
  meshes.set(part.name, mesh);
  assembly.add(mesh);
}

async function loadAll(): Promise<void> {
  const results = await Promise.allSettled(parts.map(loadPart));
  for (const part of parts) {
    const mesh = meshes.get(part.name);
    if (mesh) addToggle(part, mesh);
  }
  applyExplode();
  applySeeThrough();
  const failed = parts.filter((_, i) => results[i].status === 'rejected').map((p) => p.name);
  statusEl.textContent = failed.length
    ? `Could not load: ${failed.join(', ')}`
    : isTouch
      ? 'Drag to rotate · pinch to zoom · two fingers to move'
      : 'Drag to orbit · scroll to zoom · right-drag to pan';
}

// Optional starting state from the URL, e.g. ?explode=0.6&solid
// Download links for the printable pieces, saved under plain file names
const downloadsEl = document.querySelector<HTMLDivElement>('#downloads')!;
const downloads: [label: string, url: string, fileName: string][] = [
  ['Cover', coverUrl, 'wingspan_cover.stl'],
  ['Handle', handleUrl, 'wingspan_cover_handle.stl'],
];
if (debug) downloads.push(['Test ring', testRingUrl, 'wingspan_cover_test_ring.stl']);
for (const [label, url, fileName] of downloads) {
  const link = document.createElement('a');
  link.href = url;
  link.download = fileName;
  link.textContent = label;
  downloadsEl.append(link);
}

const isTouch = window.matchMedia('(pointer: coarse)').matches;
const panelEl = document.querySelector<HTMLDetailsElement>('#panel')!;
// On small screens start with the panel folded so the model has the whole screen
if (window.matchMedia('(max-width: 600px)').matches) panelEl.open = false;

const query = new URLSearchParams(location.search);
if (query.has('panel')) panelEl.open = true;
if (query.has('explode')) explodeEl.value = query.get('explode')!;
if (query.has('solid')) seeThroughEl.checked = false;

explodeEl.addEventListener('input', applyExplode);
seeThroughEl.addEventListener('change', applySeeThrough);

// On tall, narrow screens the camera has to stand further back to keep the whole assembly in view.
const distanceFactor = (aspect: number): number => Math.max(1, 0.85 / aspect);
let currentFactor = 1;

function resize(): void {
  const w = window.innerWidth;
  const h = window.innerHeight;
  renderer.setSize(w, h, false);
  camera.aspect = w / h;
  camera.updateProjectionMatrix();
  // rescale the distance to the target, keeping any zoom the user has applied
  const factor = distanceFactor(camera.aspect);
  camera.position.sub(controls.target).multiplyScalar(factor / currentFactor).add(controls.target);
  currentFactor = factor;
}
window.addEventListener('resize', resize);
resize();

renderer.setAnimationLoop(() => {
  controls.update();
  renderer.render(scene, camera);
});

void loadAll();
