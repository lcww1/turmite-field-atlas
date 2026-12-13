// detect RULE LOWER_BOUND
#include "walker.hpp"

int main(int argc,char** argv) {
    try {
        if (argc!=3) throw std::invalid_argument("detect RULE LOWER_BOUND");
        constexpr int N=262144;
        Step begin=std::stoll(argv[2]), start=begin+N;
        if (begin<0) throw std::invalid_argument("negative time");
        Walker walker(argv[1]);
        walker.advance(begin);
        std::vector<Pose> a(N);
        std::vector<int> prefix(N);
        for(int i=0;i<N;i++) {
            a[i]=walker.pose; walker.advance(1);
            if(i) {
                int j=prefix[i-1];
                while(j && a[i].heading!=a[j].heading) j=prefix[j-1];
                prefix[i]=j+(a[i].heading==a[j].heading);
            }
        }
        const int p=N-prefix.back();
        if(p>65536) throw std::runtime_error("no candidate");
        int dx=x(a[p].cell)-x(a[0].cell), dy=y(a[p].cell)-y(a[0].cell);
        if(!dx && !dy) throw std::runtime_error("zero drift");
        std::cerr<<"candidate "<<p<<" "<<dx<<" "<<dy<<"\n";
        auto ring=walker.certify(p,dx,dy);
        Step clock=start, path=0, pose=0, full=0;
        // Each slot still holds the event exactly p moves after the newly
        // restored event. The first mismatch going backwards fixes the onset.
        while (clock>0 && !path) {
            walker.undo();
            --clock;
            auto &later=ring[p-1-int((start-1-clock)%p)];
            auto current=walker.sample();
            bool same_cell=(x(later.pose.cell)-x(current.pose.cell)==dx &&
                            y(later.pose.cell)-y(current.pose.cell)==dy);
            bool same_pose=same_cell && later.pose.heading==current.pose.heading;
            if (!full && (!same_pose || later.read!=current.read)) full=clock+1;
            if (!pose && !same_pose) pose=clock+1;
            if (!same_cell) path=clock+1;
            later=current;
        }
        walker.advance(full-clock);
        auto trace=walker.certify(p,dx,dy);
        // Every eventual positional period preserves the direction of each
        // edge. A shorter generator would give a proper divisor of p.
        for (int q=1; q<p; ++q) {
            if (p%q) continue;
            bool repeats=true;
            for (int i=0; i<p && repeats; ++i)
                repeats=trace[i].pose.heading==trace[(i+q)%p].pose.heading;
            if (repeats) throw std::runtime_error("nonprimitive heading cycle");
        }
        std::cerr<<"onsets "<<path<<" "<<pose<<" "<<full<<"\n";
        std::cout<<"phase,x,y,incoming_heading,read\n";
        for (int i=0; i<p; ++i) {
            const auto s=trace[i];
            std::cout<<i<<','<<x(s.pose.cell)<<','<<y(s.pose.cell)<<','
                     <<s.pose.heading<<','<<int(s.read)<<'\n';
        }
    } catch (const std::exception &e) {
        std::cerr<<e.what()<<'\n';
        return 1;
    }
}
