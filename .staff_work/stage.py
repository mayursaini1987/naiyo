from pathlib import Path
import shutil, hashlib, json
roots = {'backend': Path(r'C:\dev\xampp\htdocs\naiyo_backend'), 'admin': Path(r'C:\dev\projects\reactjs\naiyo\admin-panel')}
files = {'backend': ['api/staff/helpers.php','api/staff/index.php','api/registration/media.php','api/admin/handlers/operations.php'], 'admin': ['src/App.jsx','src/components/AdminDrawers.jsx']}
manifest = {}
for group, paths in files.items():
 for rel in paths:
  src = roots[group] / rel
  dest = Path('.staff_work') / group / rel
  dest.parent.mkdir(parents=True, exist_ok=True)
  shutil.copyfile(src, dest)
  manifest[str(src)] = hashlib.sha256(src.read_bytes()).hexdigest()
Path('.staff_work/manifest.json').write_text(json.dumps(manifest))
