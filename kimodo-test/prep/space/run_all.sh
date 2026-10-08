#!/bin/bash
. /workspace/tools/pw-venv/bin/activate
run(){ for a in 1 2; do python drive.py "$@" && return 0; echo "RETRY $1"; sleep 20; done; echo "FAILED $1"; }
run startled_flinch "4|A person stands still, then suddenly flinches back in fright, raising both arms to shield the face, then slowly lowers the arms and recovers."
run hands_in_pockets "4|A person stands still and slowly slides both hands into the front pockets of the coat, then stands relaxed."
run wary_look "6|A person stands still and warily looks to the left and then to the right up the street, turning the head and shoulders."
run stiff_jog_stop "6|A person jogs forward stiffly, then gradually slows down and comes to a stop."
run sidestep_dodge "6|A person walks forward, quickly sidesteps to the right to dodge something, then recovers and continues walking forward."
run chained_sequence "2|A person jogs forward stiffly and slows to a stop." "2|A person slides both hands into the coat pockets." "2|A person warily looks to the left and then to the right." "2|A person suddenly flinches back, startled." "2|A person quickly sidesteps to the side, then walks forward."
echo ALL_DONE
