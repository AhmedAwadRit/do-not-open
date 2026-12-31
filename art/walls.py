"""What is pinned to the walls. The handbook says the paper is blank, so two of the thirty are. No two came off the same machine.
Several point at something that works in the room. None of them says what to do about it, and none is the only place a thing can be learned."""
import math
import numpy as np
from scipy import ndimage as nd
from ink import Print, noise, smooth, blur, halftone
INK, BLK, RED, BLUE, NAVY, GRN, VIO, BIRO, PEN, PCL = (36, 34, 36), (24, 24, 28), (164, 34, 28), (44, 70, 124), (30, 42, 80), (28, 86, 56), (92, 52, 150), (30, 40, 104), (26, 26, 34), (74, 76, 82)
W = {}; PT = 2.54 / 2.84   # one letter of a ten-pitch typewriter
def D(i, page='pr_wall', **kw):
    def go(fn): W['paper_%d' % i] = (fn, page, kw); return fn
    return go
def pin(s, *xs):
    for x in xs: s.shade(1 - .6 * s.ell(x, 3.2, .45))
def tick(s, x, y, z=1., col=BIRO, how='biro'): s.ink(s.stroke([(x, y), (x + 1.0 * z, y + 1.1 * z), (x + 3.0 * z, y - 2.0 * z)], .38, .08), col, how)
def rule(s, ls, t=.18, col=INK, how='litho', k=1.): s.ink(s.lines(ls, t), col, how, k)

@D(0)
def papering(s):   # a works order, typed on a form that was made for something else
    s.paper((204, 196, 166), .4); s.ink(s.rect(5, 5, 69, 12), GRN, 'letterpress'); s.ink(s.text(7, 9.9, 'WORKS ORDER', 'helvb', 4), (206, 200, 172), 'silk'); s.ink(s.text(67, 9.9, 'W 118', 'helvb', 4, 'r'), (206, 200, 172), 'silk'); rule(s, [[(5, y), (69, y)] for y in np.arange(17, 95, 5.2)], .12, GRN)
    s.ink(s.typed(6, 16.2, 'JOB    PAPERING, DESK 11', None, 'typed', PT * 1.62), BLK, 'type'); s.ink(s.typed(6, 21.4, 'YEAR   ROOM MEASURED   SHEETS\n\n1961   6.1 x 5.2 m     1 layer\n1964   5.9 x 5.0 m     2\n1970   5.4 x 4.7 m     3\n1978   4.9 x 4.4 m     4\n1985   4.5 x 4.1 m     5\n1987   4.4 x 4.0 m     6', None, 'typed', PT * 1.62, 5.2, fill=.4), BLK, 'type')
    s.ink(s.typed(6, 68.2, 'Paper over what is there. Do not strip.\nIf the wall sounds hollow, it is the\nroom. Knock somewhere else.', None, 'typed', PT * 1.62, 5.2, fill=.4), BLK, 'type'); s.ink(s.hand(40, 91, 'done  RW', 'h_clerk', 6, 20), BIRO, 'biro'); s.fold(y=50); pin(s, 37)
@D(1)
def tea(s):   # ruled with a ruler by somebody who cares
    s.paper((210, 208, 200), .3); s.ink(s.hand(37, 13.2, 'TEA ROTA', 'h_caps', 12, 60, at='c'), (150, 30, 30), 'felt'); s.ink(s.stroke([(16, 15.8), (58, 15.2)], .6), (150, 30, 30), 'felt'); X = (6, 24, 46, 68); Y = [20 + i * 8.4 for i in range(9)]; rule(s, [s.rough([(X[0], y), (X[-1], y)], .06) for y in Y] + [s.rough([(x, Y[0]), (x, Y[-1])], .06) for x in X], .24, BIRO, 'biro')
    for x, t in zip(X, ('day', 'makes it', 'sugars')): s.ink(s.hand(x + 1.4, 26, t, 'h_neat', 4.6), BIRO, 'biro')
    for i, (a, b, c, f, col) in enumerate((('Mon', 'Wren', 'none', 'h_neat', PEN), ('Tue', 'dh', '2', 'h_old', BIRO), ('Wed', 'dh again', '2', 'h_old', BIRO), ('Thu', 'INES', '1 and a biscuit', 'h_ines', (20, 90, 60)), ('Fri', 'whoever is on', '', 'h_neat', PEN), ('Sat', 'the other one', 'they bring their own', 'h_small', PCL), ('Sun', 'the other one', '', 'h_small', PCL))):
        for x, t, w in zip(X, (a, b, c), (15, 19.6, 19.6)):
            if t: s.ink(s.hand(x + 1.4, 34.4 + i * 8.4, t, f if x > 6 else 'h_neat', 5.6 if f != 'h_neat' else 4.8, w), col if x > 6 else BIRO, 'biro')
    s.ink(s.hand(7, 91.6, 'always make two', 'h_small', 7, 60), PCL, 'pencil'); s.mug(56, 84, 40, .7); s.drops(4, .5); s.tape(37, 2.6, 16, 6.4, .04)
@D(2)
def crossword(s):   # torn out of the evening paper
    s.paper((196, 190, 172), .6, tooth=1.6, fibre=.9); G = ['GUARD..', 'E.....#', 'R.#.M..', 'A...A..', 'L.#.R#.', 'D.....#', '#..#...']; G = ['#GUARD###', '#E#######', '#RED#KEYS', '#A###E###', 'BLUE#TEAS', '#D###T###', '###PULLED', '#####E###', 'MARZIPAN#']
    c = 6.2; x0, y0 = 9, 16; s.ink(s.text(37, 9.6, 'THE SMALL HOURS CROSSWORD', 'timesb', 4.2, 'c', 62), INK, 'letterpress'); rule(s, [[(6, 11.4), (68, 11.4)]], .3, INK, 'letterpress'); black = [s.rect(x0 + i * c, y0 + j * c, x0 + (i + 1) * c, y0 + (j + 1) * c) for j, r in enumerate(G) for i, q in enumerate(r) if q == '#']; s.ink(np.clip(sum(black), 0, 1), INK, 'letterpress'); rule(s, [[(x0, y0 + j * c), (x0 + 9 * c, y0 + j * c)] for j in range(10)] + [[(x0 + i * c, y0), (x0 + i * c, y0 + 9 * c)] for i in range(10)], .2, INK, 'letterpress')
    for n, i, j in ((1, 1, 0), (2, 1, 2), (3, 5, 2), (4, 0, 4), (5, 5, 4), (6, 3, 6), (7, 0, 8)): s.ink(s.text(x0 + i * c + .5, y0 + j * c + 1.7, str(n), 'helv', 1.6), INK, 'letterpress')
    for i, q in enumerate('GUARD'): s.ink(s.hand(x0 + (i + 1.5) * c, y0 + 4.8, q, 'h_caps', 6, at='c'), BIRO, 'biro')
    for i, q in enumerate('TEAS'): s.ink(s.hand(x0 + (i + 5.5) * c, y0 + 4 * c + 4.8, q, 'h_caps', 6, at='c'), BIRO, 'biro')
    for i, q in enumerate('KEYS'): s.ink(s.hand(x0 + (i + 5.5) * c, y0 + 2 * c + 4.8, q, 'h_caps', 6, at='c'), BIRO, 'biro')
    A = ('ACROSS', '1 Keeps it shut (5)', '2 The colour of a button (3)', '3 I, II and III (4)', '4 Sad, like a sky you have not seen (4)', '5 Rounds in a mug (4)', '6 What the handle was (6)', '7 Almond paste. Do not say it to a computer (8)'); B = ('DOWN', '1 Regional manager. Wet (6)', '3 It is on. For two (6)')
    y = 77.6
    for j, (col, x, w) in enumerate(((A, 6, 35), (B, 44, 24))):
        y = 76.6
        for t in col: m, y = s.para(x, y, w, t, 'timesb' if t.isupper() else 'times', 2.15, 1.16); s.ink(m, INK, 'letterpress')
    s.torn('l', 1.2); s.torn('b', .9); s.fold(x=37, d=.6)
@D(3)
def drill(s):   # what the poster on the noticeboard is a poster of
    s.paper((212, 206, 188), .35); s.ink(s.frame(3.6, 3.6, 70.4, 96.4, .8), RED, 'litho'); s.ink(s.rect(3.6, 3.6, 70.4, 17), RED, 'litho'); s.ink(s.text(37, 13, 'IN CASE OF FIRE', 'helvb', 7.2, 'c', 58), (222, 216, 198), 'silk'); y = 24.5
    for i, t in enumerate(('Remain seated. A guard who stands up has begun to leave.', 'Pull the alarm. This is to inform the fire.', 'Press the three keys on the desk, in the order on the poster headed DRILL, and in no other.', 'If water enters the room, the drill is going well.', 'Do not use the lift. Do not use the stairs. There are no stairs.', 'Assemble at the assembly point. The assembly point is your chair.')):
        s.ink(s.ell(9.6, y - 1.1, 2.7), RED, 'litho'); s.ink(s.text(9.6, y - 1.1, str(i + 1), 'helvb', 3.6, 'cm'), (222, 216, 198), 'silk'); m, y2 = s.para(15, y, 52, t, 'helv', 3.1, 1.26); s.ink(m, INK, 'litho'); y = max(y2, y + 6) + 2.4
    s.ink(s.text(37, 94.4, 'Notice F.3   To be displayed where it will burn last', 'helv', 2.2, 'c', 60), RED, 'litho'); s.dogear('br', 22); pin(s, 6, 68)
@D(4)
def exchange(s):   # telephone exchange engineer's card, buff, ruled in red and blue
    s.paper((206, 186, 138), .4); s.ink(s.text(5, 8, 'EXCHANGE', 'gothicb', 4.4), BLK, 'litho'); s.ink(s.text(69, 8, 'Line record', 'gothic', 3.4, 'r'), BLK, 'litho'); X = (5, 17, 33, 69); Y = [12 + i * 6.3 for i in range(12)]; rule(s, [[(5, y), (69, y)] for y in Y], .14, BLUE); rule(s, [[(x, 12), (x, Y[-1])] for x in X], .2, RED)
    for x, t in zip(X, ('Line', 'State', 'Remarks')): s.ink(s.text(x + .9, 16.4, t, 'gothicb', 2.7), BLK, 'litho')
    for i, r in enumerate((('101', 'good', 'Control. Rarely rung.'), ('118', 'good', 'Works'), ('250', 'good', 'Stores'), ('304', 'good', 'Desk 11'), ('404', 'none', 'Personnel. Not found'), ('418', 'early', 'Rings before it is dialled'), ('617', 'good', 'No desk on the plan.'), ('', '', 'Picks up. Kettle in background.'), ('555', 'good', 'Outside. Somebody\'s mother'))):
        s.ink(s.hand(X[0] + 1, 22.8 + i * 6.3, r[0], 'h_neat', 4.4, 10) if r[0] else np.zeros((s.H, s.W), np.float32), PEN, 'biro'); r[1] and s.ink(s.hand(X[1] + 1, 22.8 + i * 6.3, r[1], 'h_clerk', 5.4, 14), PEN, 'biro'); s.ink(s.hand(X[2] + 1, 22.8 + i * 6.3, r[2], 'h_clerk', 5.4, 33.5), PEN, 'biro')
    s.ink(s.typed(5, 88, 'LINE TEST 05.00 DAILY. LINES MAY CROSS.', None, 'pica', PT * .98), BLK, 'type'); s.holes([(37, 95.5)], 3.2); s.thumb(62, 80, .4, .25)
@D(5)
def union(s):   # letterpress, whatever type was in the case
    s.paper((214, 198, 150), .35, tooth=1.3); L = [('NATIONAL UNION OF', 'timesb', 4.6, 12), ('WATCHMEN', 'fat', 11.4, 21), ('AND ALLIED TRADES', 'timesb', 4.6, 29), ('BRANCH MEETING', 'helvcb', 11, 42)]
    for t, f, z, y in L: s.ink(s.text(37, y, t, f, z, 'cm', 62), BLK, 'letterpress')
    rule(s, [[(8, 33.4), (66, 33.4)], [(8, 34.4), (66, 34.4)]], .35, RED, 'letterpress'); y = 54
    for t in ('Motion 1. That the door be kept shut. Carried, 5 to 0.', 'Motion 2. That guards be told what is behind it. Lost, 5 to 1. There were five present.', 'Motion 3. That the sixth be asked to leave. Not put.', 'Any other business: the chairs.'): m, y = s.para(8, y, 58, t, 'bookman', 2.75, 1.32); s.ink(m, BLK, 'letterpress'); y += 1.7
    s.ink(s.text(37, 91.4, 'ALL WELCOME. SOMEBODY MUST STAY BEHIND.', 'helvb', 2.9, 'c', 62), RED, 'letterpress'); s.fold(y=33.3, d=.7); s.fold(y=66.6, d=.7); pin(s, 6, 68)
@D(6)
def roster(s):   # nine-pin printer, paper with the strips still on
    s.paper((212, 212, 204), .2, fibre=.2); s.holes([(2.4, 2.2 + i * 4.47) for i in range(22)] + [(71.6, 2.2 + i * 4.47) for i in range(22)], 2, False); rule(s, [[(4.8, 0), (4.8, 100)], [(69.2, 0), (69.2, 100)]], .1, (150, 150, 146)); T = ['NIGHT ROSTER       DEC 1987', '===========================', 'DATE   DESK 11    RELIEVED', '----   -------    --------', '14/12  0416       NO', '15/12  0416       NO', '16/12  0416       NO', '17/12  0416       NO', '18/12  0416       NO', '19/12  0416       --', '20/12  (PAPERED)  --', '21/12  0417       NO', '22/12  0417       NO', '23/12  0417       NO', '24/12  0417       NO', '25/12  0417       NO', '', 'NOTE: NO IS A FORECAST.', '', '0418 STARTS 21/12 06:00'][:20]
    s.ink(s.typed(8.4, 10, '\n'.join(T), None, 'plex', PT * 2.28, 4.3, jit=0, fill=0), (52, 48, 66), 'dots'); s.fold(y=2.4); s.fold(y=97.6)
@D(7)
def cat(s):   # drawn in crayon, copied, put up everywhere. There is only one everywhere
    s.paper((208, 208, 204), .15, fibre=.3); s.ink(s.hand(37, 17.5, 'CAT', 'h_caps', 18, 46, at='c'), INK, 'copy'); O = [(24, 56), (21.5, 44), (22.5, 36), (22, 25.6), (28.6, 31.6), (37, 30.4), (45.4, 31.6), (52, 25.6), (51.5, 36), (52.5, 44), (50, 56)]; B = s.stroke(O, 1.1, .3); B = np.maximum(B, s.stroke([(24, 56), (20, 66), (21, 72.6), (53, 72.6), (54, 66), (50, 56)], 1.1, .3)); B = np.maximum(B, s.stroke([(53, 71), (62, 68), (64, 59), (60, 54)], 1.4, .3)); B = np.maximum.reduce([B, s.ell(30.6, 42, 3.1, 3.8) - s.ell(30.6, 42, 2.1, 2.9), s.ell(43.4, 42, 3.1, 3.8) - s.ell(43.4, 42, 2.1, 2.9), s.ell(30.6, 42.4, .7, 2.3), s.ell(43.4, 42.4, .7, 2.3), s.poly([(35.4, 47.4), (38.6, 47.4), (37, 49.4)]), s.stroke([(37, 49.4), (37, 51.4), (33.8, 52.8)], .7, .1), s.stroke([(37, 51.4), (40.2, 52.8)], .7, .1)])
    for q in (-1, 1):
        for a in (-.8, .6, 2.0): B = np.maximum(B, s.stroke([(37 + q * 6, 49.6 + a * .6), (37 + q * 17, 48 + a * 2)], .45, .15))
    for i in range(6): B = np.maximum(B, s.stroke([(26 + i * 4.4, 60 + (i % 2)), (27.4 + i * 4.4, 66)], .7, .15))
    s.ink(B, INK, 'copy'); s.speckle(70)
    for y, t, z in ((81.4, 'answers to MISO, if she wants to', 6.2), (88, 'comes for egg', 6.2), (94.6, 'not lost. she knows where she is', 6.2)): s.ink(s.hand(37, y, t, 'h_ines', z, 62, at='c'), INK, 'copy')
    pin(s, 37)
@D(8)
def canteen(s):   # violet, stencil cut on a typewriter with a script ball
    s.paper((210, 208, 194), .3, tooth=1.4); s.ink(s.text(37, 11, 'Canteen', 'swash', 10, 'c', 50), VIO, 'spirit', 1.1); s.ink(s.text(37, 17.4, 'WEEK 52', 'gothicb', 4, 'c', track=.8), VIO, 'spirit', 1.1); rule(s, [s.rough([(12, 20), (62, 20)], .1)], .3, VIO, 'spirit'); R = (('MONDAY', 'Beige'), ('TUESDAY', 'Beige with sauce'), ('WEDNESDAY', 'Egg'), ('THURSDAY', 'Sauce'), ('FRIDAY', 'Fish (relax, Gerald)'), ('SATURDAY', 'What was left'), ('SUNDAY', 'What left'))
    for i, (a, b) in enumerate(R): s.ink(s.typed(8, 27 + i * 7, a, None, 'pica', PT * 1.62), VIO, 'spirit', 1.1); s.ink(s.typed(24.6, 27 + i * 7, b, None, 'pica', PT * 1.62), VIO, 'spirit', 1.1)
    m, y = s.para(8, 80, 58, 'The canteen can be found on 104.2. If you cannot get us, we are still serving.', 'schola', 3.2, 1.3); s.ink(m, VIO, 'spirit', 1.15); s.ink(s.text(37, 93.6, 'NO CREDIT. NO SEATS.', 'gothicb', 3.4, 'c'), VIO, 'spirit', 1.1); s.stain(smooth(20, 0, np.arange(s.W)[None] / s.k + (s.noise(18, 3) - .5) * 20) * .5, VIO, .08); s.drops(3, .6); s.tape(10, 3, 15, 6.4, -.6); s.tape(64, 3, 15, 6.4, .6)
@D(9)
def lift(s):   # a card from the lift makers, 1934, deco, moved from another building
    s.paper((198, 180, 136), .8); s.ink(s.frame(4, 4, 70, 96, .6), INK, 'letterpress'); s.ink(s.frame(5.4, 5.4, 68.6, 94.6, .2), INK, 'letterpress'); s.ink(s.text(37, 19, 'LIFT', 'gothicb', 15, 'cm', 50, track=2), INK, 'letterpress'); s.ink(s.poly([(14, 19), (19, 22), (19, 16)], [(60, 19), (55, 16), (55, 22)]), RED, 'letterpress'); y = 34
    for t in ('This lift comes down.', 'Passengers wishing to go up are asked to consider why.', 'It carries six persons, or one person and what they ordered.', 'It may be watched on Channel 2. Guards who watch it will find that it arrives.'): m, y = s.para(11, y, 52, t, 'gothic', 3.6, 1.34, at='c'); s.ink(m, INK, 'letterpress'); y += 3.0
    s.ink(s.text(37, 89, 'MAKERS: HOLLIS & DROP', 'gothicb', 2.7, 'c', track=.5), INK, 'letterpress'); s.fold(y=50); s.torn('t', .6); pin(s, 8, 66)
@D(10)
def blueprint(s):   # white on blue: the drawing the door was not made from
    s.rgb[:] = (32, 62, 118); s.cut(); s.shade(1 + (s.noise(26, 4) - .5) * .34 + (s.noise(.5, 2) - .5) * .10); C = (196, 210, 226); J = lambda m, k=.9: s.ink(m, C, 'silk', k); J(s.frame(3, 3, 71, 97, .3)); J(s.frame(22, 14, 50, 74, .5)); J(s.frame(24.5, 16.5, 47.5, 74, .25)); J(s.frame(27, 20, 45, 44, .25)); J(s.frame(27, 48, 45, 70, .25)); J(s.ell(43.8, 46, 1.1) - s.ell(43.8, 46, .7)); J(s.lines([[(19, y), (22, y)] for y in (22, 44, 66)] + [[(19, y + 4), (22, y + 4)] for y in (22, 44, 66)] + [[(19, y), (19, y + 4)] for y in (22, 44, 66)], .3))
    J(s.lines([[(22, 78), (50, 78)], [(22, 76), (22, 79.4)], [(50, 76), (50, 79.4)], [(55, 14), (55, 74)], [(52, 14), (56.4, 14)], [(52, 74), (56.4, 74)], [(44.8, 46), (60, 40)]], .16)); J(s.text(36, 81.4, '1 0 0 0', 'gorton', 2.4, 'c')); J(s.text(56.4, 34, '2 1 0 0', 'gorton', 2.4)); J(s.text(60.4, 40.6, 'HANDLE', 'gorton', 2.1)); J(s.text(60.4, 43.4, '(TO BE ADDED)', 'gorton', 1.35)); J(s.text(36, 10.6, 'DOOR, EXISTING. ELEVATION', 'gorton', 3, 'c', 60)); y = 86.4
    for i, t in enumerate(('1. OPENS INWARD. SEE NOTE 2.', '2. INWARD FOR WHOM: NOTE 3.', '3. THERE IS NO NOTE 3.')): J(s.text(6, y + i * 3.4, t, 'gorton', 2.2))
    rule(s, [[(47, 83), (71, 83)], [(47, 83), (47, 97)]], .25, C, 'silk'); J(s.text(49, 87.4, 'DRG 11/61', 'gorton', 2.6)); J(s.text(49, 91.6, 'DRAWN: AFTER', 'gorton', 2.2)); s.fold(y=50, d=1.4); s.fold(x=37, d=1.4, side=-1); w = np.exp(-(np.abs(np.arange(s.H)[:, None] / s.k - 50) / .3) ** 2) * s.noise(3, 3); s.cover(w, (190, 200, 212), .8); s.dogear('bl', 12)
@D(11)
def sight(s):   # optician's chart. Read it from the chair
    s.paper((214, 212, 202), .25, fibre=.2); s.ink(s.text(37, 6.8, 'READ ALOUD, ONE EYE AT A TIME', 'helvb', 2.3, 'c', track=.3), INK, 'litho'); y = 10.5
    for t, z in (('D', 22), ('O N', 15.5), ('O T O', 11), ('P E N T', 8), ('H E D O O', 5.8), ('R W H E N I', 4.4), ('T K N O C K S', 3.3), ('H O W E V E R', 2.7), ('P O L I T E L Y', 2.2)): s.ink(s.text(37, y + z * .36, t, 'scholab', z, 'cm', 62), BLK, 'litho'); y += z * .72 + 3.7
    rule(s, [[(5, 95), (69, 95)]], .3, RED); s.ink(s.text(5, 98 - .9, 'Test card 5', 'helv', 1.9, safe=2), INK, 'litho'); rule(s, [[(12, 64.13), (62, 64.13)]], .6, GRN); pin(s, 6, 68); s.fold(y=48, d=.6)
@D(12)
def stations(s):   # back of a brown envelope: somebody has been up and down the dial
    s.paper((178, 142, 92), .3, fibre=1.3); rule(s, [[(0, 0), (37, 40)], [(74, 0), (37, 40)]], .3, (140, 106, 62)); s.shade(1 - .08 * s.poly([(0, 0), (74, 0), (37, 40)])); s.ink(s.hand(8, 52, 'RADIO', 'h_tall', 9.5, 40), PEN, 'biro'); rule(s, [s.rough([(8, 54), (30, 53.4)], .1)], .4, PEN, 'biro')
    for i, (a, b) in enumerate((('89.1', 'slow. it likes this one'), ('93.7', 'weather (whose??)'), ('97.3', "DON'T write it down"), ('101.9', 'talk. they take calls'), ('106.6', 'nothing. turn it up'))): s.ink(s.hand(8, 62 + i * 7.4, a, 'h_tall', 6.6, 14), PEN, 'biro'); s.ink(s.hand(25, 62 + i * 7.4, b, 'h_tall', 6.6, 44), PEN, 'biro')
    s.ink(s.stroke([(7, 79.4), (22, 74), (7.4, 75), (21, 79)], .5), (150, 30, 30), 'biro'); s.torn('t', 1.6); s.crumple(.6); s.tape(37, 6, 20, 7, .1)
@D(13)
def gerald(s):   # engraved letterhead, electric typewriter, a very important secretary
    s.paper((214, 210, 194), .25, fibre=.2); s.ink(s.text(37, 11.4, 'The Company', 'swash', 8, 'c'), NAVY, 'engraved'); s.ink(s.text(37, 15.8, 'OFFICE OF THE REGIONAL MANAGER', 'times', 2.6, 'c', track=.5), NAVY, 'engraved'); s.ink(s.typed(8, 25, '21 December 1987', None, 'exec', PT * 1.5), BLK, 'carbon', 1.4); s.ink(s.typed(8, 33, 'To the guard on nights:\n\nMr Gerald is fed ONE pinch at midnight.\nHe does not take tea. He is not to be\nput in a mug, however briefly.\n\nHe does not care for tapping. He has\nremarked on it.\n\nHe signs your hours and keeps your\npassword. Kindly do not ask him for\nit. You have been told his name.', None, 'exec', PT * 1.62, 3.6), BLK, 'carbon', 1.4); s.ink(s.typed(8, 80, 'For Mr Gerald,', None, 'exec', PT * 1.5), BLK, 'carbon', 1.4); s.ink(s.stroke([(9, 88), (13, 85), (17, 88.4), (21, 85.4), (25, 88), (28, 86), (30, 87.4)], .5, .3), NAVY, 'biro'); s.ink(s.typed(8, 94.6, '(dictated, bubbles omitted)', None, 'exec', PT * 1.3), BLK, 'carbon', 1.4); s.fold(y=33.4); s.fold(y=66.7, side=-1); s.drops(5, .22)
@D(14)
def heat(s):   # stencilled onto the back of a carton
    s.rgb[:] = (164, 128, 84); s.cut(); fl = np.sin(np.arange(s.W)[None] / s.px * 2 * np.pi / 7.5); s.shade(1 + fl * .035 + (s.noise(14, 4) - .5) * .16 + (s.noise(.4, 2) - .5) * .12); s.z += fl * .15; y = 17
    for t, z in (('LEAVE', 14), ('IT AT 18', 12), ('OVER 37', 12.4), ('THE PAPER', 10.6), ('COMES OFF', 10.6)): s.ink(s.text(37, y, t, 'stencil', z, 'cm', 62), BLK, 'stencil'); y += z * .5 + 8.4
    s.ink(s.hand(37, 92, 'and then you have to look at it', 'h_quick', 7.6, 60, at='c'), PEN, 'biro'); s.torn('t', 1.2); s.torn('b', 1.6); s.torn('r', 1.1)
@D(15)
def child(s):   # somebody's child was asked to draw where they work
    s.paper((210, 206, 188), .3, tooth=1.4); C = lambda m, c, k=1.: s.ink(m, c, 'crayon', k); r = s.R
    C(sum(s.stroke([(4 + i * 3.1, 78 + r.rand() * 2), (3.4 + i * 3.1 + r.rand(), 88 + r.rand() * 3)], 1.3) for i in range(22)).clip(0, 1), (60, 130, 60)); C(np.maximum.reduce([s.stroke([(17, 78), (17, 38), (57, 38), (57, 78)], 1.5, .4), s.stroke([(14, 39), (37, 20), (60, 39)], 1.5, .4)]), (170, 44, 34)); D_ = s.rect(29, 50, 45, 78); C(D_ * (np.sin(np.arange(s.W)[None] / s.k * 3.1 + np.arange(s.H)[:, None] / s.k * 1.2) > -.35), (70, 70, 80)); C(s.stroke([(29, 78), (29, 50), (45, 50), (45, 78)], 1.4, .3), BLK); C(s.ell(42, 65, 1.1), (214, 170, 40))
    sun = np.maximum.reduce([s.ell(63, 14, 5)] + [s.stroke([(63 + math.cos(a) * 6.6, 14 + math.sin(a) * 6.6), (63 + math.cos(a) * 9.4, 14 + math.sin(a) * 9.4)], .9, .1) for a in np.arange(0, 6.2, .7)]); C(sun, (220, 170, 40))
    def man(x, y, c, h): C(np.maximum.reduce([s.ell(x, y, 3) - s.ell(x, y, 2.1), s.stroke([(x, y + 3), (x, y + 11)], 1.0), s.stroke([(x, y + 11), (x - 3, y + 17)], 1.0), s.stroke([(x, y + 11), (x + 3, y + 17)], 1.0), s.stroke([(x - 4.4, y + h), (x, y + 5), (x + 4.4, y + h)], 1.0)]), c); C(np.maximum.reduce([s.ell(x - 1, y - .4, .4), s.ell(x + 1, y - .4, .4), s.stroke([(x - 1.2, y + 1), (x, y + 1.5), (x + 1.2, y + 1)], .4, .05)]), c)
    man(9.4, 60.6, (40, 70, 150), 8); man(37, 57, (196, 190, 170), 1); s.ink(s.hand(37, 97 - 1.2, 'my mum at the door. and the other mum', 'h_plain', 6.4, 66, at='c'), (40, 70, 150), 'felt'); s.fold(x=37); s.fold(y=50); s.tape(37, 2.6, 15, 6, 0)
@D(16)
def sky(s):   # from a magazine: the night sky over a place that has one
    s.rgb[:] = (22, 30, 58); s.cut(); s.shade(1 + (s.noise(30, 4) - .5) * .3); C = (214, 210, 190); L = lambda m, k=.95: s.cover(m, C, k); s.cover(s.rect(0, 0, 74, 13), (200, 192, 166)); s.ink(s.text(5, 9.2, 'THE SKY TONIGHT', 'gothicb', 5.4, 'l', 64), (22, 30, 58), 'silk'); cx, cy, R = 37, 49, 31; L(s.ell(cx, cy, R) - s.ell(cx, cy, R - .3)); r = np.random.RandomState(8)
    for _ in range(150):
        a, q = r.rand() * 6.3, R * math.sqrt(r.rand()) * .97; x, y = cx + math.cos(a) * q, cy + math.sin(a) * q
        if abs(x - 37) < 12.4 and abs(y - 49) < 12.4: continue
        L(s.ell(x, y, r.choice((.18, .25, .38)))) 
    P5 = {2: (37, 40), 4: (28, 49), 5: (37, 49), 6: (46, 49), 8: (37, 58)}; [L(s.ell(x, y, .95)) for x, y in P5.values()]; L(s.lines([[P5[4], P5[2], P5[6], P5[8], P5[5]]], .16), .7); L(s.text(48, 54.4, 'THE KITE', 'gothic', 2.3)); E = [[(16, 36), (21, 33), (25, 37), (30, 34)], [(50, 27), (55, 32), (60, 30), (61, 37)], [(18, 60), (22, 66), (29, 69)], [(48, 68), (54, 64), (58, 57)]]
    for l, (n, x, y) in zip(E, (('THE CHAIR', 14, 31), ('THE LESSER CAT', 40, 24.4), ('THE KETTLE', 20.4, 58.4), ('THE RELIEF', 45, 61.4))): L(s.lines([l], .14), .6); [L(s.ell(x, y, .6)) for x, y in l]; L(s.text(x, y, n, 'gothic', 1.9))
    s.cover(s.rect(0, 85, 74, 100), (200, 192, 166)); m, y = s.para(5, 89.6, 64, 'Hold the chart above your head and face north. Underground, lie on your back and use the ceiling. The Kite is drawn without lifting the pencil.', 'schola', 2.2, 1.28); s.ink(m, (22, 30, 58), 'silk'); s.fold(x=37, d=.6); s.staple(1.4, 30, 1.57); s.staple(1.4, 70, 1.57)
@D(17)
def posture(s):   # Welfare, 1974: a two-colour poster about sitting
    s.paper((206, 200, 178), .3); O, K = (206, 98, 34), (40, 38, 40); s.ink(s.rect(4, 4, 70, 62), O, 'litho', .95); w = (214, 206, 182); S = lambda m, c=w: s.cover(m, c, .97)
    S(s.ell(27, 16, 4.6)); S(s.poly([(23.4, 21.6), (30.8, 21.6), (31.6, 40), (24, 41)])); S(s.poly([(24, 36.6), (45.4, 36.6), (45.4, 41.4), (24, 42)])); S(s.poly([(41, 38), (45.4, 38), (45.4, 55), (50.6, 55), (50.6, 57.4), (41, 57.4)])); S(s.poly([(28.4, 24), (31, 23.4), (42.4, 33.4), (41.2, 35.4), (29, 27.6)]))
    S(s.rect(17.4, 20, 20.4, 43, .8), K); S(s.rect(18, 42.4, 41, 45.4, .8), K); S(s.rect(28, 45, 30.6, 54), K); S(s.poly([(17, 57.6), (29.3, 52.4), (41.4, 57.6), (41.4, 59), (29.3, 55), (17, 59)]), K); S(s.lines([[(29, 48 + 1.6 * i), (29, 48 + 1.6 * i)] for i in range(2)], .4), K)
    a = np.linspace(-.5, 3.6, 24); S(s.lines([[(29.3 + 20 * math.cos(t), 48 + 4.4 * math.sin(t)) for t in a]], .7), K); S(s.poly([(9.2, 47.6), (13.6, 47.8), (10.4, 44)]), K); s.ink(s.text(66, 16.4, 'SIT', 'helvcb', 12.4, 'r'), K, 'silk'); s.ink(s.text(66, 27.2, 'UP', 'helvcb', 12.4, 'r'), K, 'silk'); y = 69
    for t in ('Face the desk. The door is behind you. This is good for the neck.', 'Up to NINE turns of the chair are permitted in a shift. Nobody has reported back on ten.'): m, y = s.para(5, y, 64, t, 'helv', 3.4, 1.3); s.ink(m, K, 'litho'); y += 2
    s.ink(s.text(5, 95.4, 'Welfare 17', 'helvb', 2.3), O, 'litho'); pin(s, 7, 67); s.dogear('tr', 12)
@D(18)
def clockcard(s):   # guard 0416's card. It was not collected
    s.paper((210, 188, 132), .4, fibre=.4); s.cut(s.poly([(9, .2), (73.6, .2), (73.6, 99.8), (.4, 99.8), (.4, 9)])); s.ink(s.text(9, 13.4, 'No.', 'timesb', 4), INK, 'letterpress'); s.ink(s.typed(17, 13.4, '0416', None, 'pica', PT * 2.4), BLK, 'type'); s.ink(s.text(9, 22, 'Name', 'timesb', 4), INK, 'letterpress'); s.ink(s.hand(21, 21.6, 'I. Marsh', 'h_ines', 8, 34), BIRO, 'biro'); X = (5, 19, 44, 69); Y = [27 + i * 6.4 for i in range(10)]; rule(s, [[(5, y), (69, y)] for y in Y] + [[(x, 27), (x, Y[-1])] for x in X], .2, (150, 50, 40), 'letterpress')
    for x, t in zip(X, ('Day', 'In', 'Out')): s.ink(s.text(x + 1, 31.6, t, 'timesb', 3.4), INK, 'letterpress')
    for i, (d, a, b) in enumerate((('MO', '00:00', '06:00'), ('TU', '00:00', '06:00'), ('WE', '00:00', '06:01'), ('TH', '00:00', '06:14'), ('FR', '00:00', '09:40'), ('SA', '00:00', '00:00'), ('SU', '00:00', ''))):
        for x, t in zip(X, (d, a, b)):
            if t: s.ink(s.typed(x + 2, 38 + i * 6.4 + s.R.normal(0, .25), t, None, 'line', PT * 2, jit=2), (92, 40, 90), 'carbon', 1.3)
    s.ink(s.hand(6, 93.4, 'never clocked out. do we pay them?', 'h_clerk', 6.2, 62), (150, 30, 34), 'biro'); s.thumb(60, 12, .3, .3)
@D(19)
def inventory(s):   # carbon copy, third sheet down
    s.paper((214, 196, 190), .25, tooth=.8, fibre=.3); C = (58, 54, 96); R = ['INVENTORY         DESK 11 (NIGHTS)', '', 'DOOR, GREY                    1', 'CHAIR, ORANGE                 1', 'GUARD                         1', 'BULB                          1', 'CLOCK, WALL, WITH BATTERY     1', 'SMOKE DETECTOR, WITH DITTO    1', 'LAMP, VIOLET, WITHOUT         1', 'CAT                           1', 'MANAGER, REGIONAL             1', 'PLANT (KEY NOT INCLUDED)      1', 'DUCK                          1', 'WALLS                       3-4', '', 'NOTHING IS MISSING.', 'SOMETHING IS EXTRA.']; s.ink(s.typed(6, 12, '\n'.join(R), None, 'pica', PT * 1.95 * .98, 4.55, fill=.5), C, 'carbon', 1.25)
    for i in range(12):
        if i != 2: tick(s, 65.4, 20.6 + i * 4.55, .9)
    s.ink(s.stroke([(63.5, 28.6), (69, 32)], .5), (150, 30, 30), 'biro'); s.ink(s.hand(7, 93, 'who counted?', 'h_brush', 5, 40), BIRO, 'biro'); s.holes([(3, 36.6), (3, 63.4)], 2.7); s.crumple(.35)
@D(20)
def personnel(s):   # a very soft letter about leave
    s.paper((206, 212, 214), .2, fibre=.5); s.ink(s.text(8, 11.6, 'Personnel', 'cooper', 6.6), (30, 90, 96), 'litho'); s.ink(s.rect(8, 14.2, 66, 14.9), (30, 90, 96), 'litho'); s.ink(s.text(66, 11.6, 'Room not found', 'schola', 2.8, 'r'), (30, 90, 96), 'litho'); y = 24
    for t in ('Dear Guard 0416,', 'Thank you for your request for leave. We were moved by it, and have passed it to the door.', 'The door has asked us to say that you may leave at any time, and that it would hold itself open for you.', 'We think this is kind, and that you should on no account accept.', 'We enclose a form R-1. It is the only one, so please do not spoil it.'): m, y = s.para(8, y, 58, t, 'schola', 3.05, 1.42); s.ink(m, BLK, 'litho'); y += 2.2
    s.ink(s.text(8, y + 1.6, 'With warmth,', 'schola', 3.05), BLK, 'litho'); s.ink(s.hand(9, y + 11, 'P. Tibbs', 'sign2', 12, 34), (30, 90, 96), 'biro'); s.fold(y=33.3); s.fold(y=66.6, side=-1); pin(s, 37)
@D(21)
def jobsheet(s):   # pink copy of a job sheet: one cover a night
    s.paper((214, 170, 166), .25, fibre=.3); s.ink(s.text(5, 9, 'WORKS', 'helvb', 6), RED, 'litho'); s.ink(s.text(69, 9, 'No 118', 'helvb', 6, 'r'), RED, 'litho'); X, Y = (5, 26, 69), (13, 20, 27, 34, 78, 88); rule(s, [[(5, y), (69, y)] for y in Y] + [[(5, 13), (5, 88)], [(69, 13), (69, 88)], [(26, 13), (26, 34)]], .25, RED)
    for y, t, v in ((13, 'Location', 'Desk 11'), (20, 'Fault', 'cover will not lift'), (27, 'Found', 'cover not meant to lift')): s.ink(s.text(6, y + 4.4, t, 'helv', 2.6), RED, 'litho'); s.ink(s.hand(28, y + 5, v, 'h_quick', 7, 39), (40, 42, 90), 'carbon', 1.4)
    for i, t in enumerate(('lifted it.', 'we do one a night. it is in the', 'agreement. guard asked for all', 'ten. told guard about agreement.', 'covers are for comfort of desk.', '', "didn't look underneath.")): t and s.ink(s.hand(8, 41 + i * 5.6, t, 'h_quick', 7.2, 58), (40, 42, 90), 'carbon', 1.4)
    s.ink(s.text(6, 82, 'Signed for by', 'helv', 2.6), RED, 'litho'); s.ink(s.hand(30, 86.4, 'the desk', 'h_quick', 7.4, 30), (40, 42, 90), 'carbon', 1.4); s.ink(s.text(37, 94.6, 'PINK COPY: KEEP UNTIL FADED', 'helvb', 2.5, 'c', track=.2), RED, 'litho'); s.torn('t', .5, .6); s.thumb(14, 70, -.4, .3)
@D(22)
def sweep(s):   # sweepstake, in everybody's handwriting
    s.paper((210, 208, 196), .3); rule(s, [[(0, y), (74, y)] for y in np.arange(6, 100, 3.52)], .1, (150, 180, 200), 'litho', .7); s.ink(s.hand(37, 11.6, 'WHEN WILL IT OPEN?', 'h_caps', 10, 64, at='c'), (30, 40, 110), 'felt'); s.ink(s.hand(37, 18.4, '10p a square. winner takes tin', 'h_caps', 5.6, 52, at='c'), (30, 40, 110), 'biro'); X = [6 + i * 12.4 for i in range(6)]; Y = [21.4 + i * 10.1 for i in range(7)]; rule(s, [s.rough([(X[0], y), (X[-1], y)], .08) for y in Y] + [s.rough([(x, Y[0]), (x, Y[-1])], .08) for x in X], .28, (30, 40, 110), 'biro'); r = np.random.RandomState(3); F = [('RW', 'h_neat', PEN), ('dh', 'h_old', BIRO), ('Ines', 'h_ines', (20, 90, 60)), ('pp', 'h_clerk', (120, 30, 34)), ('G.', 'h_plain', (30, 90, 110))]; hrs = ('12', '1', '2', '3', '4', '5')
    for j in range(6):
        for i in range(5):
            s.ink(s.hand(X[i] + .9, Y[j] + 3.6, '%s.%02d' % (hrs[j], i * 12), 'h_neat', 2.9), PCL, 'pencil'); n, f, c = F[(i * 3 + j * 2 + (i * j) % 3) % 5]
            if (i, j) not in ((3, 4), (0, 2)): s.ink(s.hand(X[i] + 6.2, Y[j] + 8.6, n, f, 5.8 if f != 'h_neat' else 4.6, 10, at='c'), c, 'biro')
    s.ink(s.hand(7, 87.6, '6.00 is not on here, because the shift ends', 'h_neat', 4.4, 60), PEN, 'biro'); s.ink(s.hand(7, 94, 'then where do I put my 10p', 'h_small', 7, 52), PCL, 'pencil'); pin(s, 37)
@D(23)
def blankpage(s):   # printed by the government, corrected by a guard
    s.paper((208, 204, 190), .35); s.ink(s.text(37, 48, 'This page is intentionally\nleft blank.', 'times', 4.6, 'c', 60), INK, 'litho'); s.ink(s.text(37, 95, '304', 'times', 3, 'c'), INK, 'litho'); s.ink(s.hand(22, 62, "no it isn't", 'h_thin', 9, 36), PCL, 'pencil'); s.ink(s.hand(40, 71, 'it is on the other side', 'h_small', 7, 30), BIRO, 'biro'); s.holes([(3.2, 25), (3.2, 50), (3.2, 75)], 3); s.fold(y=49.6, d=.6)
@D(24)
def inspection(s):   # mimeographed typescript under a rubber stamp
    s.paper((200, 204, 190), .3, tooth=1.4); s.ink(s.typed(8, 14, 'INSPECTION', None, 'elite', PT * 2.5), BLK, 'type'); rule(s, [[(8, 16.4), (54, 16.4)]], .5, BLK, 'type'); s.ink(s.typed(8, 25, 'The inspector calls at FOUR.\n\nGuards will stand, and stay standing.\n\nThe desk will be left as it was found.\nThe inspector knows how it was found.\n\nGuards will not ask what the inspector\nis inspecting.\n\nIf the number of things in the room is\nnot the correct number, it will be\nmade correct.', None, 'elite', PT * 1.70 * .9, 4.35), BLK, 'type'); st = Print('st2', 34, 14, s.k, s.mm, 14, safe=.02); g = np.clip(st.frame(.8, .8, 33.2, 13.2, .8) + st.text(17, 7, 'NO CATS', 'helvcb', 9, 'cm', 28), 0, 1); g = nd.rotate(g, -8, reshape=True, order=1); m = np.zeros((s.H, s.W), np.float32); y0, x0 = round(77 * s.k), round(32 * s.k); q = g[:s.H - y0, :s.W - x0]; m[y0:y0 + q.shape[0], x0:x0 + q.shape[1]] = q; s.ink(m, RED, 'stamp'); s.fold(y=50); s.tape(9, 3, 15, 6, -.6); s.tape(65, 3, 15, 6, .6)
@D(25)
def clipping(s):   # the evening paper, 1964: the page the binder has lost
    s.paper((194, 184, 156), .8, tooth=1.7, fibre=1.); s.ink(s.text(6, 7, 'THE EVENING LANTERN', 'timesb', 2.6), INK, 'letterpress'); s.ink(s.text(68, 7, '1964', 'times', 2.6, 'r'), INK, 'letterpress'); rule(s, [[(6, 8.4), (68, 8.4)]], .25, INK, 'letterpress'); s.ink(s.text(37, 17.4, 'GUARD "ONLY', 'timesb', 9.8, 'c', 62), INK, 'letterpress'); s.ink(s.text(37, 26.6, 'STEPPED OUT"', 'timesb', 9.8, 'c', 62), INK, 'letterpress'); X, Y = np.meshgrid(np.arange(s.W) / s.k, np.arange(s.H) / s.k); f = s.rect(6, 31, 46, 60); g = .38 + .3 * (noise(s.H, s.W, 7 * s.k, 5, 3) - .5) + .012 * (Y - 31); d = s.rect(20, 34, 33, 60); g = np.where(d > .5, .86, g); g = np.where(s.rect(30.6, 34, 33, 60) > .5, .05, g); g = np.where(s.ell(26.4, 50, .7) > .5, .3, g); g = np.where((s.ell(38.6, 41.4, 1.9, 2.3) + s.poly([(35.4, 60), (35.8, 47), (37.6, 44.4), (39.8, 44.4), (41.4, 47), (42, 60)])) > .5, .97, g); s.ink(np.where(f > .5, halftone(g, .55 * s.px, .785), 0), INK, 'letterpress'); s.ink(s.text(6, 62.6, 'The door, yesterday. Guard (right) is not related.', 'helv', 1.75, maxw=40), INK, 'letterpress')
    T = 'A night guard who left a desk for what colleagues call a minute has been back for longer than anyone can account for. The door, which is grey, was found open at six in the morning and shut at five. "Only stepped out," the guard told this paper, from both sides of it. The Company said that nothing had been opened, and that it had been closed again at once. Asked how, a spokesman said that was the right question. It has not been opened since.'.split(); n1 = 19; cols = ((48.6, 32.6, 19.4, T[:n1]), (6, 67, 19.4, T[n1:n1 + 22]), (27.4, 67, 19.4, T[n1 + 22:n1 + 43]), (48.6, 67, 19.4, T[n1 + 43:]))
    for x, y, w, q in cols:
        if q: m, _ = s.para(x, y, w, ' '.join(q), 'times', 2.72, 1.17, just=True); s.ink(m, INK, 'letterpress')
    rule(s, [[(26.4, 65), (26.4, 97 - 3)], [(47.7, 32), (47.7, 94)]], .12, INK, 'letterpress'); s.torn('r', .8); s.torn('b', 1.2); s.fold(y=64, d=.7)
@D(26)
def tune(s):   # a page of music. Somebody has coloured the notes in
    s.paper((208, 202, 180), .45); s.ink(s.text(37, 10.4, 'Slow Music', 'schola', 6.6, 'c'), INK, 'litho'); s.ink(s.text(68, 15, 'Trad., arr. Desk 11', 'times', 2.5, 'r'), INK, 'litho'); s.ink(s.text(6, 15, 'Patiently', 'timesb', 2.7), INK, 'litho'); COL = ((40, 150, 70), (190, 44, 34), (44, 84, 180), (214, 170, 40)); H = (6, 4.5, 7.5, 3); T = (0, 2, 1, 3, 3, 1, 0, 2)
    for j in range(5):
        y0 = 24 + j * 14.6; rule(s, [[(6, y0 + i * 1.5), (68, y0 + i * 1.5)] for i in range(5)] + [[(x, y0), (x, y0 + 6)] for x in (6, 37, 68)], .13); s.ink(s.text(7.4, y0 + 5.0, '&' if False else 'C', 'timesb', 5), INK, 'litho')
        for i in range(8):
            x = 15 + i * 6.7; n = T[i] if j == 0 else s.R.randint(4); y = y0 + 9 - H[n]
            if j < 1 or i < 6: s.ink(np.maximum(s.poly([(x + math.cos(a) * 1.15 - math.sin(a) * .1, y + math.sin(a) * .78 - math.cos(a) * .25) for a in np.linspace(0, 6.28, 18)[:-1]]), s.rect(x + .95, y - 5, x + 1.15, y)), INK, 'litho')
            if j == 0: s.ink(s.ell(x + .5, y0 - 3.6, 1.35), COL[n], 'crayon')
    s.ink(s.hand(6, 98 - 3, 'it plays it first. you only have to agree', 'h_loop', 4.6, 62), PCL, 'pencil'); s.staple(2.4, 50, 1.57); s.fold(x=37, d=.5)
@D(27)
def errors(s):   # Quality, 1986: a poster with a graph on it
    s.paper((212, 212, 206), .15, fibre=.2); B, O = (28, 58, 120), (206, 60, 40); s.ink(s.rect(0, 0, 74, 30), B, 'litho'); s.ink(s.text(5, 14, 'TO ERR', 'helvb', 11), (222, 222, 214), 'silk'); s.ink(s.text(5, 25, 'IS LOGGED', 'helvb', 11, maxw=64), (222, 222, 214), 'silk'); rule(s, [[(9, 38), (9, 74), (69, 74)]], .5, B); x = [14, 25, 36, 47, 58, 66]; y = [70, 66, 68, 58, 61, 40]; s.ink(s.lines([list(zip(x, y))], 1.0), O, 'litho'); [s.ink(s.ell(a, b, 1.3), O, 'litho') for a, b in zip(x, y)]; rule(s, [[(9, 50), (69, 50)]], .25, B)
    for a, t in zip(x, ('12', '1', '2', '3', '4', '5')): s.ink(s.text(a, 77.6, t, 'helv', 2.6, 'c'), B, 'litho')
    s.ink(s.text(11, 48.8, 'THREE: the lever', 'helvb', 2.6), B, 'litho'); m, y = s.para(5, 84, 64, 'One mistake is human. Two is a pattern. After three the desk will let you put everything back, and we will all say no more about it.', 'helv', 2.9, 1.3); s.ink(m, INK, 'litho'); s.ink(s.text(69, 96, 'Quality Circle (one member)', 'helv', 2.1, 'r'), B, 'litho'); pin(s, 6, 68)
@D(28)
def blank1(s): s.paper((206, 200, 182), .6); s.fold(y=50); s.fold(x=37, side=-1); s.thumb(66, 92, .5, .25); s.tape(37, 2.6, 16, 6.4, -.03); s.dogear('tr', 14)
@D(29)
def blank2(s): s.paper((198, 202, 204), .35); s.crumple(1.0); s.fold(y=33.3); s.fold(y=66.6, side=-1); s.torn('b', 2.2); pin(s, 37)
