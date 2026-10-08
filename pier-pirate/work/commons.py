import json, sys, urllib.request, urllib.parse
UA={'User-Agent':'CEC-harbour-sfx/1.0 (cecartworld@gmail.com)'}
def q(term, n=12):
    u='https://commons.wikimedia.org/w/api.php?'+urllib.parse.urlencode(dict(action='query',generator='search',gsrsearch=term+' filetype:audio',gsrnamespace=6,gsrlimit=n,prop='imageinfo',iiprop='url|size|mime|extmetadata|mediatype',format='json'))
    d=json.load(urllib.request.urlopen(urllib.request.Request(u,headers=UA)))
    for p in (d.get('query',{}).get('pages',{}) or {}).values():
        ii=p['imageinfo'][0]; m=ii.get('extmetadata',{})
        print(f"{p['title'][:70]:70} | {m.get('LicenseShortName',{}).get('value','?'):14} | {ii['size']//1024}KB | {ii['url']}")
for t in sys.argv[1:]:
    print('###',t); q(t)
