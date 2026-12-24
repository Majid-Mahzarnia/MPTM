"""Offline executable protocol model, not RouterOS execution.
Control publication is a set. Delayed observations represent OSPF convergence.
Data routes are represented by 0 (closed), 1 (SSTP), 2 (IPsec).
"""
from dataclasses import dataclass,field
import unittest
def lane(n): return n//16
def successor(n): return 16*lane(n)+(n+1)%16
@dataclass
class Master:
    route:int=0; token:int=-1; trial:int=-1; retired:int=-1
    seq:int=0; quiet:int|None=None; sent:int=0; renewed:int=0
    seen:int=0; proved:int=0; stable:int=0; requested:int=0
    signal:set=field(default_factory=set)
    def close(self):
        self.route=0; self.signal.clear(); self.token=self.trial=self.retired=-1
        self.quiet=None; self.stable=0
    def step(self,t,desired,ack,actual_ack):
        if self.token>=0:
            if self.token in ack or self.trial in ack: self.seen=t
            if (self.token in ack and self.token in actual_ack) or (self.trial in ack and self.trial in actual_ack): self.proved=t
            if self.route!=desired or t-self.renewed>=40 or t-self.seen>=12 or t-self.proved>=12:
                self.close(); return
        if self.trial>=0:
            if desired!=self.requested or t-self.sent>=22:
                self.close(); return
            accepted=self.trial in ack and self.trial in actual_ack and ack <= {self.token,self.trial}
            self.stable=self.stable+1 if accepted else 0
            if self.stable>=3:
                self.retired,self.token=self.token,self.trial
                self.seq=self.token%16; self.trial=-1
                self.signal={self.token}; self.route=self.requested
                self.renewed=self.seen=self.proved=t; self.stable=0
            return
        if self.token<0:
            if ack: self.quiet=None
            elif self.quiet is None: self.quiet=t
            if self.quiet is not None and t-self.quiet>=25 and desired in (1,2):
                self.seq=(self.seq+1)%16; self.trial=16*desired+self.seq
                assert self.trial not in ack
                self.requested=desired; self.signal={self.trial};self.sent=t
            return
        if self.retired>=0 and self.retired not in ack: self.retired=-1
        if t-self.renewed>=12 and self.retired<0 and ack=={self.token}:
            self.trial=successor(self.token);assert self.trial not in ack
            self.requested=self.route; self.signal={self.token,self.trial};self.sent=t;self.stable=0
@dataclass
class Return:
    route:int=0;token:int=-1;retired:int=-1;candidate:int=-1
    stable:int=0;quiet:int|None=None;armed:bool=False;lastGood:int=0;fresh:int=0
    ack:set=field(default_factory=set)
    def close(self):
        self.route=0; self.token=self.retired=self.candidate=-1
        self.stable=0;self.armed=False;self.quiet=None;self.ack.clear()
    def step(self,t,sig):
        proposed=-1
        if self.token<0:
            if not sig:
                if self.quiet is None:self.quiet=t
                if t-self.quiet>=18:self.armed=True
            else:self.quiet=None
            if self.armed and len(sig)==1:
                x=next(iter(sig))
                if 16<=x<48:proposed=x
        else:
            good=False
            if self.token in sig:
                if len(sig)==1:
                    good=True;self.ack={self.token};self.retired=-1
                elif len(sig)==2 and self.retired in sig:
                    good=True
                elif len(sig)==2 and self.retired<0 and successor(self.token) in sig:
                    good=True;proposed=successor(self.token)
            if good:self.lastGood=t
            if t-self.lastGood>=12 or t-self.fresh>=55:self.close();return
        if proposed>=0:
            if self.candidate==proposed:self.stable+=1
            else:self.candidate=proposed;self.stable=1
            if self.stable>=3:
                assert self.route in (0,lane(proposed))
                self.retired,self.token=self.token,proposed
                self.route=lane(proposed); self.ack={self.token}
                if self.retired>=0:self.ack.add(self.retired)
                self.fresh=self.lastGood=t;self.stable=0;self.candidate=-1
        else:self.stable=0;self.candidate=-1
def run(end=600, desired=lambda t:1, signal_delay=4, ack_delay=4, inject_signal=lambda t,x:x, inject_ack=lambda t,x:x, reboot=None):
    m,u=Master(),Return(); sh={};ah={}; rows=[]
    for t in range(0,end+1,2):
        if reboot and reboot[0]==t:
            if reboot[1]=='IR':m=Master()
            else:u=Return()
        s=inject_signal(t,sh.get(t-signal_delay,set()).copy())
        a=inject_ack(t,ah.get(t-ack_delay,set()).copy())
        m.step(t,desired(t),a,u.ack.copy())
        u.step(t,s)
        sh[t]=m.signal.copy();ah[t]=u.ack.copy()
        rows.append((t,m.route,u.route,m.token,u.token))
        assert not(m.route and u.route and m.route!=u.route),(t,m,u)
    return rows
class Cases(unittest.TestCase):
    def test_normal_renew_wrap(self):
        r=run(); active=[x for x in r if x[0]>=70]
        self.assertTrue(all(x[1:3]==(1,1) for x in active))
        self.assertGreater(len({x[3] for x in active}),10)
    def test_ipsec(self):
        r=run(desired=lambda _:2);self.assertEqual(r[-1][1:3],(2,2))
    def test_health_switch(self):
        r=run(desired=lambda t:1 if t<160 else 2)
        self.assertEqual(next(x for x in r if x[0]==160)[1],0)
        self.assertEqual(r[-1][1:3],(2,2))
    def test_total_loss(self):
        r=run(desired=lambda t:1 if t<160 else 0)
        self.assertEqual(r[-1][1:3],(0,0))
    def test_un_restart(self):
        r=run(reboot=(160,'UN'));self.assertEqual(r[-1][1:3],(1,1))
        self.assertTrue(any(x[1]==0 for x in r if 160<=x[0]<=200))
    def test_ir_restart(self):
        r=run(reboot=(160,'IR'));self.assertEqual(r[-1][1:3],(1,1))
    def test_ack_loss(self):
        r=run(inject_ack=lambda t,x:set() if 160<=t<240 else x)
        self.assertEqual(r[-1][1:3],(1,1))
        self.assertTrue(any(x[1]==0 for x in r if 160<=x[0]<=240))
    def test_signal_loss(self):
        r=run(inject_signal=lambda t,x:set() if 160<=t<240 else x)
        self.assertEqual(r[-1][1:3],(1,1))
        self.assertTrue(any(x[2]==0 for x in r if 160<=x[0]<=240))
    def test_stale_ack(self):
        m=Master(trial=17,requested=1,sent=0,signal={17})
        for t in (2,4,6):m.step(t,1,{17},set())
        self.assertEqual(m.route,0);self.assertEqual(m.stable,0)
    def test_plaintext_excluded(self):
        r=run(desired=lambda _:3)
        self.assertEqual(r[-1][1:3],(0,0))
if __name__=="__main__":unittest.main(verbosity=2)
