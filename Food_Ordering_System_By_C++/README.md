# Food Ordering System (C++)

A console-based food ordering program written in **C++** using object-oriented programming. A customer enters a name, picks items from a menu, sees an order summary with the total price, and the order is saved to a text file.

## Overview

| | |
|---|---|
| University | Ahsanullah University of Science and Technology (AUST), Dept. of EEE |
| Type | Course project (Structured/Object-Oriented Programming in C++) |
| Language | C++ (standard library only: `iostream`, `fstream`, `vector`) |
| Source | [`src/food_ordering_system.cpp`](src/food_ordering_system.cpp) |

## Features

- Menu with 5 items and prices in Taka
- Order multiple items in one session
- Order summary with the total
- Every order is appended to `userdata.txt`

| No. | Item | Price (Tk) |
|---|---|---|
| 1 | Burger | 150 |
| 2 | Pizza | 350 |
| 3 | Singara | 60 |
| 4 | Pasta | 170 |
| 5 | coolDrinks | 80 |

## Class Design

| Class | Role |
|---|---|
| `food` | One menu item: private name and price, read through getters (`gtNam`, `gtPri`) |
| `food2` | The menu: a `vector<food>` filled in the constructor, with `displayMenu()` |
| `Order` | The items a customer has chosen, with `Total()` |
| `Customer` | Customer name plus their `Order`, with `displayCustomerInfo()` |
| `saveUserData()` | Appends the customer, items and total to `userdata.txt` |

## How to Build and Run

```bash
g++ -std=c++17 src/food_ordering_system.cpp -o food_ordering
./food_ordering        # on Windows: food_ordering.exe
```

## Sample Run

Input: name `Rahim`, then items 1, 2 and 5. Console output at the end:

```
Customer: Rahim
Order:
Burger        - Tk :150
Pizza         - Tk :350
coolDrinks    - Tk :80
Total:       580 TK
```

`userdata.txt` then contains:

```
Customer: Rahim
Ordered Items:
Burger     - Tk150
Pizza      - Tk350
coolDrinks - Tk80
Total: Tk580
```

## Possible Improvements

- Quantity per item and a way to remove items
- Input validation (a non-numeric entry currently breaks the input loop)
- Load the menu from a file instead of hard-coding it
- Use more descriptive names than `food2`, `v1` and `Q`

## Folder Structure

```
Food_Ordering_System_By_C++/
├── README.md
└── src/    C++ source code
```
