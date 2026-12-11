#include <iostream>
#include <fstream>
#include <vector>
using namespace std;

class food
{
private:
    string x;
    double y;

public:
    food(const string& name, double price) : x(name), y(price) {}

    string gtNam() const
    {
        return x;
    }

    double gtPri() const
    {
        return y;
    }
};
class food2
{
private:
    vector<food> p;
public:
    food2()
    {
        v1(food("Burger    ", 150));
        v1(food("Pizza     ",  350));
        v1(food("Singara   ", 60));
        v1(food("Pasta     ", 170));
        v1(food("coolDrinks", 80));
    }
    void v1(const food& item)
    {
        p.push_back(item);
    }
    void displayMenu() const
    {
        cout << "food ITEM:\n";
        for (int i = 0; i < p.size(); ++i)
            cout << i + 1 << ". " << p[i].gtNam() << "- " << p[i].gtPri() << " Tk" << "\n";
    }
    const vector<food>& Q() const
    {
        return p;
    }
};
class Order
{
private:
    vector<food> T;
public:
    void v1(const food& item)
    {
        T.push_back(item);
    }
    void displayOrder() const
    {
        cout << "Order:\n";
        for (const auto& item : T)
            cout << item.gtNam() << "    - Tk :" << item.gtPri() << "\n";
    }
    const vector<food>& getOrderedItems() const
    {
        return T;
    }
    double Total() const
    {
        double total = 0;
        for (const auto& item : T) total += item.gtPri();
        return total;
    }
};
class Customer
{
private:
    string name;
    Order order;
public:
    Customer(const string& n) : name(n) {}
    void placeOrder(const food& item)
    {
        order.v1(item);
    }
    void displayCustomerInfo()
    {
        cout << "Customer: " << name << "\n";
        order.displayOrder();
        cout << "Total:       " << order.Total()<< " TK" << "\n";
    }
    const string& gtNam() const
    {
        return name;
    }
    const Order& getOrder() const
    {
        return order;
    }
};
void saveUserData(const Customer& customer)
{
    ofstream file("userdata.txt", ios::app);
    if (file.is_open())
    {
        file << "Customer: " << customer.gtNam() << "\n";
        file << "Ordered Items:\n";
        for (const auto& item : customer.getOrder().getOrderedItems())
            file << item.gtNam() << " - Tk" << item.gtPri() << "\n";
        file << "Total: Tk" << customer.getOrder().Total() << "\n\n";
        file.close();
    }
}
int main()
{
    food2 menu;
    string name;
    cout << "Enter your name: ";
    getline(cin, name);
    Customer customer(name);
    char choice;
    do
    {
        menu.displayMenu();
        cout << "Enter the item number to order : ";
        int itemNumber;
        cin >> itemNumber;
        if (itemNumber >= 1 && itemNumber <= menu.Q().size())
        {
            customer.placeOrder(menu.Q()[itemNumber - 1]);
            cout << "Item added to the order.\n";
        }
        cout << "Do you want to order another item? (y/n): ";
        cin >> choice;
    }
    while (choice == 'y' || choice == 'Y');
    customer.displayCustomerInfo();
    saveUserData(customer);
    return 0;
}

