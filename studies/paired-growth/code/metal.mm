#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#include <fstream>
#include <iostream>
#include <vector>
#include <stdexcept>
using namespace std;

NSString *source = @R"msl(
#include <metal_stdlib>
using namespace metal;
struct Trial {
    int x,y,h,west,east,south,north,offset,length,rule;
};
struct Answer {
    int arrival, reflected, firstBlocks, secondBlocks;
};
int bits(device const uchar *raw, int rule, int i, int flip) {
    return ((rule >> raw[i]) & 1) ^ flip;
}
int block(device const uchar *raw,int rule,int i,int flip){
    int v=0;
    for(int k=0;k<4;k++)v=2*v+bits(raw,rule,i+k,flip);
    return v;
}
kernel void classify(device const Trial *trials [[buffer(0)]],
                     device const uchar *colours [[buffer(1)]],
                     device Answer *answers [[buffer(2)]],
                     uint lane [[thread_position_in_grid]]) {
    Trial a=trials[lane];
    device const uchar *r=colours+a.offset;
    int max0=max(a.east-a.west,a.north-a.south);
    int gap=0;
    for(int i=0;i<a.length;i++){
        a.h=(a.h+(bits(r,a.rule,i,0)?1:3))&3;
        if(a.h==0)a.y++;
        if(a.h==1)a.x++;
        if(a.h==2)a.y--;
        if(a.h==3)a.x--;
        a.west=min(a.west,a.x); a.east=max(a.east,a.x);
        a.south=min(a.south,a.y); a.north=max(a.north,a.y);
        if(max(a.east-a.west,a.north-a.south)>max0){gap=i+1;break;}
    }
    Answer ans={gap,-1,0,0};
    // Relative turns remove rotations. Complement all bits for the opposite chirality.
    if(gap>=14 && gap%4==2){
        int flip=bits(r,a.rule,0,0);
        int j=0;
        while(j+4<=gap && block(r,a.rule,j,flip)==3)j+=4;
        int first=j/4;
        if(first>0 && j+4<=gap && block(r,a.rule,j,flip)==1){
            j+=4;
            int pivot=j;
            while(j+4<=gap && block(r,a.rule,j,flip)==9)j+=4;
            if(j>pivot && j+2==gap && bits(r,a.rule,j,flip)==1 && bits(r,a.rule,j+1,flip)==0){
                ans.reflected=flip;ans.firstBlocks=first;ans.secondBlocks=(j-pivot)/4;
            }
        }
    }
    answers[lane]=ans;
}
)msl";
int main(int argc,char**argv){ @autoreleasepool {
    if(argc!=3)return 2;
    ifstream in(argv[1],ios::binary);
    uint32_t header[2];in.read((char*)header,sizeof header);
    auto [count,length]=header;
    vector<int32_t> trials(10*count);
    vector<unsigned char> colours(length);
    in.read((char*)trials.data(),trials.size()*4);in.read((char*)colours.data(),length);
    if(!in||!count||!length)return 3;
    for(size_t j=0;j<count;j++){
        long long off=trials[10*j+7],len=trials[10*j+8];
        if(off<0||len<0||off+len>length)return 4;
    }
    auto device=MTLCreateSystemDefaultDevice();
    if(!device)return 5;
    NSError *error=nil;
    auto lib=[device newLibraryWithSource:source options:nil error:&error];
    if(!lib){cerr<<error.localizedDescription.UTF8String;return 6;}
    auto pipeline=[device newComputePipelineStateWithFunction:[lib newFunctionWithName:@"classify"] error:&error];
    if(!pipeline)return 7;
    auto input=[device newBufferWithBytes:trials.data() length:trials.size()*4 options:MTLResourceStorageModeShared];
    auto words=[device newBufferWithBytes:colours.data() length:length options:MTLResourceStorageModeShared];
    auto results=[device newBufferWithLength:16*count options:MTLResourceStorageModeShared];
    if(!input||!words||!results)return 8;
    auto queue=[device newCommandQueue];
    auto command=[queue commandBuffer];
    auto encoder=[command computeCommandEncoder];
    [encoder setComputePipelineState:pipeline];
    [encoder setBuffer:input offset:0 atIndex:0];
    [encoder setBuffer:words offset:0 atIndex:1];
    [encoder setBuffer:results offset:0 atIndex:2];
    [encoder dispatchThreads:MTLSizeMake(count,1,1) threadsPerThreadgroup:MTLSizeMake(32,1,1)];
    [encoder endEncoding];[command commit];[command waitUntilCompleted];
    if(command.status!=MTLCommandBufferStatusCompleted)return 9;
    ofstream out(argv[2],ios::binary);out.write((char*)results.contents,16*count);
    cout<<device.name.UTF8String<<", "<<count<<" first passages, "<<length<<" input reads\n";
    return out?0:10;
}}
