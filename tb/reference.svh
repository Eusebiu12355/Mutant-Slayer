    // Hand-written reference tests
    wr("CTRL",0,'1,15,0); rd("CTRL reserved",0,7,0);
    wr("LOAD",4,32'h11223344,15,0);
    wr("LOAD",4,32'hAABBCCDD,5,0); rd("LOAD partial",4,32'h11BB33DD,0);
    wr("LOAD",4,0,0,0); rd("LOAD hold",4,32'h11BB33DD,0);
