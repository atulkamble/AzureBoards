"""Small in-memory inventory application for the Azure Boards lab."""
import argparse
import json

class Inventory:
    def __init__(self):
        self.stock = {}

    def add(self, sku, quantity):
        if not sku or type(quantity) is not int or quantity <= 0:
            raise ValueError("SKU and positive integer quantity required")
        self.stock[sku] = self.stock.get(sku, 0) + quantity

    def sell(self, sku, quantity):
        if type(quantity) is not int or quantity <= 0 or quantity > self.stock.get(sku, 0):
            raise ValueError("Invalid quantity or insufficient stock")
        self.stock[sku] -= quantity

    def low_stock(self):
        return {sku: qty for sku, qty in self.stock.items() if qty < 5}

    def report(self):
        return [{"sku": sku, "quantity": qty, "low_stock": qty < 5}
                for sku, qty in sorted(self.stock.items())]

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Inventory demo")
    parser.add_argument("--stock", type=int, default=5)
    parser.add_argument("--sell", type=int, default=1)
    args = parser.parse_args()
    inventory = Inventory()
    inventory.add("SKU-001", args.stock)
    inventory.sell("SKU-001", args.sell)
    print(json.dumps(inventory.report(), indent=2))
