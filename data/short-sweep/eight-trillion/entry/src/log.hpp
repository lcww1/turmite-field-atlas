#pragma once
#include <cstdint>
#include <zlib.h>
#include <stdexcept>
// A failure stores six unsigned LEB128 integers. The first is the increment
// in failed move number, followed by failed length, zigzag-delta x and y,
// packed phase/mirror/heading/old colour and count (0 for a blocked mirror).
struct Ledger {
    gzFile file;
    long long n=0,prior=0;
    int ex=0,ey=0;
    unsigned char buf[1<<16];int k=0;
    Ledger(std::string path){
        file=gzopen(path.c_str(),"wb1");
        if(!file)throw std::runtime_error("event file");
    }
    void flush(){
        if(gzwrite(file,buf,k)!=k)throw std::runtime_error("write");
        k=0;
    }
    void emit(uint64_t v){
        while(v>=128){buf[k++]=(v&127)|128;v>>=7;}
        buf[k++]=v;
    }
    static uint64_t sign(long long v){return v>=0?2*v:-2*v-1;}
    void log(long long t,long long len,int x,int y,int h,int old,int phase,int mirror,int edits){
        if(k>int(sizeof buf)-80)flush();
        emit(t-prior);prior=t;emit(len);emit(sign(x-ex));emit(sign(y-ey));ex=x;ey=y;
        emit((phase<<9)|(mirror<<8)|(h<<6)|old);
        emit(mirror?0:edits);++n;
    }
    void finish(){
        flush();if(gzclose(file)!=Z_OK)throw std::runtime_error("close log");
    }
};
