"""Build a Chromebook-friendly single-file preview from the main FMP page."""
from pathlib import Path
import zipfile
import re
import base64
root=Path(__file__).resolve().parents[1]
source=(root/'index.html').read_text()
for tag,file in [('<link rel="stylesheet" href="assets/profile-ui/profile.css">','assets/profile-ui/profile.css'),('<script src="assets/profile-ui/profile.js"></script>','assets/profile-ui/profile.js')]:
    content=(root/file).read_text()
    for asset in set(re.findall(r'assets/profile-ui/native/[A-Za-z0-9_.-]+', content)):
        content=content.replace(asset,'data:image/png;base64,'+base64.b64encode((root/asset).read_bytes()).decode())
    replacement='<style id="fmpProfileStyles">\n'+content+'\n</style>' if file.endswith('.css') else '<script id="fmpProfileScript">\n'+content.replace('</script','<\\/script')+'\n</script>'
    if tag in source:
        assert source.count(tag)==1
        source=source.replace(tag,replacement)
    else:
        element,identity=('style','fmpProfileStyles') if file.endswith('.css') else ('script','fmpProfileScript')
        source,count=re.subn('<'+element+' id="'+identity+'">.*?</'+element+'>',lambda _:replacement,source,flags=re.S)
        assert count==1,file
# This file and its ZIP are deliberately self-contained: no sibling profile assets.
(root/'index.html').write_text(source)
(root/'profile-preview.html').write_text(source)
with zipfile.ZipFile(root/'temporary/FMP-Profile-Settings-Preview.zip','w',zipfile.ZIP_DEFLATED) as archive:
    archive.writestr('FMP-Profile-Preview.html',source)
    archive.writestr('README.txt','Extract FMP-Profile-Preview.html, then open it in Chrome. No assets folder is required. From a puzzle, use Menu to open the sidebar, Profile, and Settings. Your existing saved stats remain on their original browser origin; local downloads use separate storage.\n')
print('Built self-contained profile-preview.html and preview ZIP')
