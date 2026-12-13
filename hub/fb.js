// Đăng nhập Google + lưu tiến độ trên Firebase (chỉ dùng khi trang chạy ngoài Claude).
// Cấu hình nằm ở firebase-config.js. Xem HUONG-DAN-DOC-LAP.md ở thư mục gốc.
import cfg from './firebase-config.js';
const V = '10.12.2';
const CDN = n => `https://www.gstatic.com/firebasejs/${V}/firebase-${n}.js`;

export async function start(cb) {
  if (!cfg || !cfg.apiKey) { cb.none(); return; }
  const [{ initializeApp }, A, F] = await Promise.all([import(CDN('app')), import(CDN('auth')), import(CDN('firestore'))]);
  const app = initializeApp(cfg);
  const auth = A.getAuth(app);
  const db = F.getFirestore(app);
  const prov = new A.GoogleAuthProvider();
  prov.setCustomParameters({ prompt: 'select_account' });
  const api = {
    async signIn() {
      try { await A.signInWithPopup(auth, prov); }
      catch (e) {
        if (/popup-blocked|operation-not-supported/.test(e.code || '')) await A.signInWithRedirect(auth, prov);
        else if (!/popup-closed|cancelled-popup/.test(e.code || '')) throw e;
      }
    },
    signOut: () => A.signOut(auth)
  };
  A.getRedirectResult(auth).catch(() => {});
  A.onAuthStateChanged(auth, u => {
    if (!u) { cb.out(api); return; }
    const sref = F.doc(db, 'users', u.uid, 'data', 'state');
    const ref = {
      get: async () => { const s = await F.getDoc(sref); return { exists: s.exists(), data: () => s.data() }; },
      set: o => F.setDoc(sref, o)
    };
    const col = {
      doc: id => ({ set: o => F.setDoc(F.doc(db, 'users', u.uid, 'essays', id), o) }),
      get: async () => { const q = await F.getDocs(F.collection(db, 'users', u.uid, 'essays')); return { docs: q.docs.map(d => ({ data: () => d.data() })) }; }
    };
    cb.in(api, { name: u.displayName || u.email || 'bạn' }, ref, col);
  });
}
