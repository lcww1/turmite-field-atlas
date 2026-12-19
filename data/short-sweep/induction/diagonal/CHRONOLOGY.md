# Checking order constraints across a transverse cut

Assume an eventual position translation of positive period P with displacement σ(d,d), d > 0 and σ = ±1. A rotation permits **either** choice of σ for any diagonal drift. Thus a contradiction at just one orientation suffices. Use q = x−y, with largest repeated value H. A distant top site is fresh on first contact and must turn from east to north. As in the [unit proof](UNIT.md), the incoming axis at a given site is fixed. All sites at depth j = H−q therefore have horizontal incoming axis for even j and vertical for odd j.

## Lists at representative sites

The sites on each level fall into d classes, identified by y modulo d. A representative with residue r has copies with y = r + bd. Translating the site by b(d,d) shifts its visit times by σbP. These formulas can use an arbitrary reference copy sufficiently far into the tail. Extending the repeated position block to integer times is a convenient equivalent description. Every actual site far enough along the drift was initially blank and untouched by the transient. The list of all visits to one such site starts at colour zero. There are finitely many visits, and one representative list per class accounts for exactly P events in total. Each time modulo P gives one event, including its ordinal position among visits to the same site.

Each visit carries two bits indicating arrival from the upper side and departure to the upper side. The upper neighbour has q one larger. At even depth R changes sides and L returns to the same side. At odd depth L changes sides and R returns to the same side. Thus choosing the incoming bit determines the other bit by the next letter of the repeated word. At the top both bits must be zero and the top must contain a visit.

For every directed lattice edge the kth departure along it must feed the kth arrival along it. Match those lists during construction. The geometry forces the copy offsets. On even depths a departure downwards goes north, increasing y by 1. On odd depths it goes west and preserves y. In the reverse direction an upward departure from even depth goes south and decreases y by 1. From odd depth it goes east. On wrapping the residue, record the resulting time shift in units of P, including σ.

## Necessary time inequalities

The imposed adjacencies give a directed graph of visits with at most one predecessor and one successor per node. Its completed version must be a single cycle winding once in time, since the P events correspond to successive times modulo P. A closed component cannot later absorb another event. If a cycle already occurs it must use every present node and have total signed time shift +1.

Otherwise each component is a chain of consecutive moves. Write S for a chain's start time. For a node i, let bᵢ be its accumulated signed copy offset and aᵢ its zero-based index in that chain. Its representative time is

    S + aᵢ − bᵢ P.

A node must follow the previous node on its own site in time. In the same chain, compare −b first and then a, since the chain has at most P nodes. For distinct chains U,V, if i on U precedes j on V, the corresponding translated chain intervals are disjoint. They contain distinct events and have consecutive integer clocks. Thus their starts must satisfy

    S_V − S_U > (bⱼ − bᵢ) P.

To detect contradictions with C chains, assign each such arc U → V weight (C+1)(bⱼ−bᵢ)+1. A positive cycle contains a positive simple cycle. Its length is at most C, so the sum of its unscaled integer differences is nonnegative. Summing the strict time inequalities would give an impossibility. The checker uses repeated longest-path relaxation to detect positive cycles. This is a necessary test only.

## Exhaustion

Suppose every transverse cut has at most M crossings each way per period. Each crossing count is the number of corresponding directed edges represented in the lists. The two directions balance by periodicity of q. Extend each site by trying both incoming bits, retaining exact ordinal edge matches, rejecting chronology contradictions, and capping both counts toward the next level at M. A site may end whenever all required upper contacts have been matched. Each level contains at most 2M visits, hence this branching is finite.

If no contacts remain toward the next level, any viable complete cycle would stop the exclusion and report a candidate. Otherwise proceed inwards. Every finite strip would have to close. The reported exclusions terminate because no complete prefix survives at a finite depth, not because an assumed width limit was imposed. The hard guards of the implementation throw an error. The positive LLR control alone deliberately looks for a candidate within five levels.

In [layers.csv](layers.csv) the depth starts at zero. The count of visits tried includes rejected extensions. Complete prefixes are surviving assignments through that depth. The LRL runs reach an empty level at depths 14, 14, 12 and 8 for (d,σ,M) equal to (2,−1,12), (3,+1,11), (4,+1,10) and (5,+1,8). The first two possible rows of the unit cases also leave no extension at depth two. Their numerical cap of 16 suffices for this cross-check. At depth two there are two upper arrivals and two upper departures. At most four Rs can occur there, and for these words the fifth R arrives by visit 18. That permits at most 15 inward contacts each way. The separate [hand proof](UNIT.md) has no cap.
