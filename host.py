"""Linux XDMA, only for this lab's 4 KiB endpoint. Overwrites offset 0."""
import os, mmap, sys
if sys.argv[1:] != ['--write-lab-window']:
    sys.exit('Confirm the lab is programmed, then pass --write-lab-window')
with mmap.mmap(-1,4096) as data:
    expected=bytes(range(256))
    data[:256]=expected
    with open('/dev/xdma0_h2c_0','wb',buffering=0) as tx:
        if os.pwrite(tx.fileno(),memoryview(data)[:256],0)!=256:
            sys.exit('Short write')
    data[:256]=bytes(256)
    with open('/dev/xdma0_c2h_0','rb',buffering=0) as rx:
        if os.preadv(rx.fileno(),[memoryview(data)[:256]],0)!=256:
            sys.exit('Short read')
    if data[:256]!=expected:
        sys.exit('Readback mismatch')
    print('PASS: 256 bytes')
