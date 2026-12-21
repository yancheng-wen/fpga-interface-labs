import csv,struct,sys
from pathlib import Path
src=Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).resolve().parents[1]/'CODEX/trace.csv'
buf=bytearray()
count=0
for row in csv.DictReader(src.open()):
 if row['valid']==row['ready']=='1':
  word=int(row['data'],16).to_bytes(8,'little')
  buf.extend(b for i,b in enumerate(word) if int(row['keep'],16)&(1<<i))
  if row['last']=='1':
   assert len(buf)==74 and buf[:14].hex()=='0200000000010200000000020800'
   assert sum(struct.unpack('>10H',buf[14:34]))%65535==0
   assert buf[14:24].hex()=='4500003c000040004011'
   assert buf[26:34]==bytes([192,168,10,2,192,168,10,1])
   assert struct.unpack('>HHHHI',buf[34:46])==(5000,5001,40,0,count)
   assert buf[46:]==bytes(range(28))
   print('PASS',count,len(buf),row['cycle'])
   count+=1;buf.clear()
assert count==3 and not buf
