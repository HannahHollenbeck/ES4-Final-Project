// Your First C++ Program

#include <iostream>

int main() {
    int ROWS = 20; 
    int COLS = 30; 

    int NUM = ROWS * COLS;
    
    for (int r = 1; r <= NUM; r++) {
        std::cout << "start[" << (r - 1) << "] = 8'b0;\n";
        if (r % COLS == 0)
            std::cout << "\n";
    }
    return 0;
}
