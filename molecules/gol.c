/**
 
-----------------------------------------------
 Authors of this Game of Life C implementation:

 Ananya Sharma
 Vishweswar Eswaran 
-----------------------------------------------

**/

#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <unistd.h> 

#define ROWS 8
#define COLUMNS 8

#define RED "\033[31m"
#define RESET "\033[0m"
#define CLEAR_SCREEN "\033[H\033[J"
#define HIDE_CURSOR "\033[?25l"
#define SHOW_CURSOR "\033[?25h"

int fabric[ROWS][COLUMNS] = {0};

// Prototypes
void seedMatrix();
void darwinUpdate();
void kanianUpdate();
int findNeighbors(int row, int col);
void renderfabric();

int main(void) {
    srand(time(NULL)); 
    seedMatrix();
    // Hide the cursor so it doesn't flicker during animation
    printf(HIDE_CURSOR);

    int generation = 0;
    while(1) { 
        printf(CLEAR_SCREEN);
        printf("Generation: %d | Press Ctrl+C to exit\n", generation++);
        
        renderfabric();

        darwinUpdate();
        kanianUpdate();
        
        // Adjust speed here: 50000 is very fast, 200000 is slower
        usleep(200000); 
    }


    printf(SHOW_CURSOR); 
    return 0;
}

void darwinUpdate() {
    int next_gen[ROWS][COLUMNS];

    for (int r = 0; r < ROWS; r++) {
        for (int c = 0; c < COLUMNS; c++) {
            int S = findNeighbors(r, c);

            if (fabric[r][c] == 1) {
                next_gen[r][c] = (S == 2 || S == 3) ? 1 : 0;
            } else {
                next_gen[r][c] = (S == 3) ? 1 : 0;
            }
        }
    }

    for (int r = 0; r < ROWS; r++) {
        for (int c = 0; c < COLUMNS; c++) {
            fabric[r][c] = next_gen[r][c];
        }
    }
}

/** * Kanian Logic (Poongundran Resonance)
 * Rule: Harmony (Even Neighbors) -> Stay. Conflict (Odd Neighbors) -> Flip.
 **/
void kanianUpdate() {
    int next_gen[ROWS][COLUMNS];

    for (int r = 0; r < ROWS; r++) {
        for (int c = 0; c < COLUMNS; c++) {
            int S = findNeighbors(r, c);

            // C_next = C_current XOR (S is Odd)
            if (S % 2 != 0) {
                next_gen[r][c] = !fabric[r][c]; // Flip state
            } else {
                next_gen[r][c] = fabric[r][c];  // Maintain state
            }
        }
    }

    // Update the fabric
    for (int r = 0; r < ROWS; r++) {
        for (int c = 0; c < COLUMNS; c++) {
            fabric[r][c] = next_gen[r][c];
        }
    }
}


int findNeighbors(int row, int col) {
    int S = 0;
    for (int x = -1; x <= 1; x++) {
        for (int y = -1; y <= 1; y++) {
            if (x == 0 && y == 0) continue;
            int ridx = (row + x + ROWS) % ROWS;
            int cidx = (col + y + COLUMNS) % COLUMNS;
            S += fabric[ridx][cidx];
        }
    }
    return S;
}

void seedMatrix() {
    for (int r = 0; r < ROWS; r++) {
        for (int c = 0; c < COLUMNS; c++) {
            // Lowered density (rand() % 4 == 0) often yields more interesting 
            // stable structures than a pure 50/50 split.
            fabric[r][c] = (rand() % 4 == 0) ? 1 : 0;
        }
    }
}

void renderfabric() {
    for (int row = 0; row < ROWS; row++) {
        for (int col = 0; col < COLUMNS; col++) {
            if (fabric[row][col]) {
                printf(RED "● " RESET);
            } else {
                printf("  "); 
            }
        }
        printf("\n");
    }
}