"""Receive from a directly connected test port with static address 192.168.10.1."""
import socket
with socket.socket(socket.AF_INET,socket.SOCK_DGRAM) as sock:
    sock.bind(('192.168.10.1',5001))
    sock.settimeout(5)
    prev=None
    for i in range(100):
        payload,source=sock.recvfrom(2048)
        if source!=('192.168.10.2',5000) or len(payload)!=32 or payload[4:]!=bytes(range(28)):
            raise ValueError('Unexpected datagram')
        n=int.from_bytes(payload[:4],'big')
        if prev is not None and n!=(prev+1)%2**32:
            raise ValueError('Sequence gap: %d to %d'%(prev,n))
        sock.sendto(payload,source)
        prev=n
    print('PASS: 100 consecutive datagrams')
