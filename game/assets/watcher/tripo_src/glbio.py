import json,struct,numpy as np
CT={5126:np.float32,5125:np.uint32,5123:np.uint16,5121:np.uint8}
NC={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}
def load(p):
    d=open(p,'rb').read(); n=struct.unpack('<I',d[12:16])[0]; j=json.loads(d[20:20+n])
    bo=20+n+8; bl=struct.unpack('<I',d[20+n:24+n])[0]; b=d[bo:bo+bl]; return j,b
def acc(j,b,i):
    a=j['accessors'][i]; v=j['bufferViews'][a['bufferView']]
    o=v.get('byteOffset',0)+a.get('byteOffset',0); c=NC[a['type']]
    return np.frombuffer(b,CT[a['componentType']],a['count']*c,o).reshape(-1,c) if c>1 else np.frombuffer(b,CT[a['componentType']],a['count'],o)
def tris(p):
    j,b=load(p); P=[];U=[];I=[];off=0
    for m in j['meshes']:
        for pr in m['primitives']:
            pos=acc(j,b,pr['attributes']['POSITION']);uv=acc(j,b,pr['attributes']['TEXCOORD_0']);ix=acc(j,b,pr['indices']).astype(np.int64)
            P.append(pos);U.append(uv);I.append(ix+off);off+=len(pos)
    return np.vstack(P),np.vstack(U),np.concatenate(I).reshape(-1,3)
def replace_image(p,out,name,png):
    j,b=load(p); img=[im for im in j['images'] if im['name']==name][0]; bvi=img['bufferView']
    # rebuild buffer with replaced view
    views=j['bufferViews']; new=bytearray(); 
    for k,v in enumerate(views):
        o=v.get('byteOffset',0); data=png if k==bvi else b[o:o+v['byteLength']]
        while len(new)%4: new.append(0)
        v['byteOffset']=len(new); v['byteLength']=len(data); new+=data
    while len(new)%4: new.append(0)
    j['buffers'][0]['byteLength']=len(new)
    js=json.dumps(j,separators=(',',':')).encode(); js+=b' '*((4-len(js)%4)%4)
    tot=12+8+len(js)+8+len(new)
    open(out,'wb').write(struct.pack('<III',0x46546C67,2,tot)+struct.pack('<I',len(js))+b'JSON'+js+struct.pack('<I',len(new))+b'BIN\x00'+bytes(new))
