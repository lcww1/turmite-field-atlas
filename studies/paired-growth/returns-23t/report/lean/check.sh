set -eu
export LEAN_PATH="$PWD/work/lean" LEAN_NUM_THREADS=3
mkdir -p work/lean
lean --version
lean -DwarningAsError=true -o work/lean/Survival.olean report/lean/Survival.lean
lean -DwarningAsError=true -o work/lean/Forward.olean report/lean/Forward.lean
lean -DwarningAsError=true -o work/lean/Arcs.olean report/lean/Arcs.lean
for f in Physical Mirror Ring Delay Square West Flow Paint Excursion Axis Entry Bands Shield Rim Passage WestGate FirstSegment LowGate Bypass ClimbClock WestAccess Digits WestReads BandTime EdgeTime Centre TurnCounts Corners HomeAccess SwitchCut UpperLoop TripClock SquareLead GateClock Insert Earlier CentreLoop CentreTime FirstCentreCut GateTraffic Interim ArrivalTime Approach Nested MapCheck Saved20 FirstZero PhysicalRank Slopes Weight20 Residues TwoRow Window WindowLogic Detours Seventh PairBounds PairMoves TwoCells PairRate Charged Saved21 ChargeCheck Weight21 Spacing SpacingLogic GapDetours GapPlacement Barrier Closure CentrePrefix CentreTurns ThreePorts Third ThirdCheck ThirdLogic ThirdMoves ThirdSides ThirdFar ThirdHistory ThirdEntry;do
    lean -DwarningAsError=true -o "work/lean/$f.olean" "report/lean/$f.lean"
done
leanchecker Survival Forward Arcs Physical Mirror Ring Delay Square West Flow Paint Excursion Axis Entry Bands Shield Rim Passage WestGate FirstSegment LowGate Bypass ClimbClock WestAccess Digits WestReads BandTime EdgeTime Centre TurnCounts Corners HomeAccess SwitchCut UpperLoop TripClock SquareLead GateClock Insert Earlier CentreLoop CentreTime FirstCentreCut GateTraffic Interim ArrivalTime Approach Nested MapCheck Saved20 FirstZero PhysicalRank Slopes Weight20 Residues TwoRow Window WindowLogic Detours Seventh PairBounds PairMoves TwoCells PairRate Charged Saved21 ChargeCheck Weight21 Spacing SpacingLogic GapDetours GapPlacement Barrier Closure CentrePrefix CentreTurns ThreePorts Third ThirdCheck ThirdLogic ThirdMoves ThirdSides ThirdFar ThirdHistory ThirdEntry
echo 'Kernel check passed.'
