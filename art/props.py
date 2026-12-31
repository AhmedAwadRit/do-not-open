"""The furniture, wall by wall. Each wall has its own file; what is left here is the east wall with the vending machine."""
from kit import *
from room import N_, S_, E_, W_
r_ = random.Random(21)

from shop import *
from north import north, cabinet, blade, carton
from east import east_things
from west import west
from bits import bits

def east():
    A = Made('east', 2048); b = A.body; P = lambda n, x, y, z, parent=None, rot=None: A.part(n, (x, y, z), rot, E_, parent)
    east_things(A)
    return A
