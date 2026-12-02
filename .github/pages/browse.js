// @license magnet:?xt=urn:btih:8e4f440f4c65981c5bf93c76d35135ba5064d8b7&dn=apache-2.0.txt Apache-2.0
// Adapted from caddy's file server browser (static hosting: the list/grid
// switch and the name filter run in the browser instead of the server).
const filterEl = document.getElementById('filter');

function applyFilter() {
	if (!filterEl) return;
	const q = filterEl.value.trim().toLowerCase();
	document.querySelectorAll('tr.file').forEach(function (el) {
		if (!q) {
			el.style.display = '';
			return;
		}
		const nameEl = el.querySelector('.name, .go-up');
		const nameVal = nameEl ? nameEl.textContent.trim().toLowerCase() : '';
		el.style.display = nameVal.indexOf(q) !== -1 ? '' : 'none';
	});
}

function setLayout(mode) {
	const listing = document.getElementById('listing');
	if (!listing) return;
	if (mode === 'grid') {
		listing.classList.add('grid');
		document.getElementById('layout-grid')?.classList.add('current');
		document.getElementById('layout-list')?.classList.remove('current');
	} else {
		listing.classList.remove('grid');
		document.getElementById('layout-list')?.classList.add('current');
		document.getElementById('layout-grid')?.classList.remove('current');
	}
	try {
		const qs = new URLSearchParams(window.location.search);
		if (mode === 'grid') qs.set('layout', 'grid');
		else qs.delete('layout');
		const s = qs.toString();
		window.history.replaceState(null, '', window.location.pathname + (s ? '?' + s : ''));
	} catch (e) {}
}

function initPage() {
	if (filterEl && !filterEl.value) {
		const p = new URL(window.location.href).searchParams.get('filter');
		if (p) filterEl.value = p;
	}
	applyFilter();

	let largest = 0;
	document.querySelectorAll('.size').forEach(function (el) {
		largest = Math.max(largest, Number(el.dataset.size || 0));
	});
	document.querySelectorAll('.size').forEach(function (el) {
		const size = Number(el.dataset.size || 0);
		const bar = el.querySelector('.sizebar-bar');
		if (bar && largest > 0) bar.style.width = (size / largest) * 100 + '%';
	});

	const layout = new URL(window.location.href).searchParams.get('layout');
	if (layout === 'grid') setLayout('grid');

	document.querySelectorAll('time').forEach(function (el) {
		const d = new Date(el.getAttribute('datetime'));
		if (!isNaN(d)) el.textContent = d.toLocaleString();
	});
}

filterEl?.addEventListener('keyup', applyFilter);
document.getElementById('layout-list')?.addEventListener('click', function (e) {
	e.preventDefault();
	setLayout('list');
});
document.getElementById('layout-grid')?.addEventListener('click', function (e) {
	e.preventDefault();
	setLayout('grid');
});
window.addEventListener('load', initPage);
// @license-end
