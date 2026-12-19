import unittest
from inventory import Inventory

class InventoryTests(unittest.TestCase):
    def setUp(self):
        self.inv = Inventory()
        self.inv.add("A", 5)

    def test_restock(self):
        self.inv.add("A", 3)
        self.assertEqual(self.inv.stock["A"], 8)

    def test_sale(self):
        self.inv.sell("A", 2)
        self.assertEqual(self.inv.stock["A"], 3)

    def test_threshold(self):
        self.assertEqual(self.inv.low_stock(), {})
        self.inv.sell("A", 1)
        self.assertEqual(self.inv.low_stock(), {"A": 4})

    def test_oversell(self):
        with self.assertRaises(ValueError):
            self.inv.sell("A", 6)
        self.assertEqual(self.inv.stock["A"], 5)

    def test_invalid_quantity(self):
        for qty in (0, -1, 1.5):
            with self.assertRaises(ValueError):
                self.inv.add("A", qty)

    def test_report(self):
        self.assertEqual(self.inv.report(), [{"sku": "A", "quantity": 5, "low_stock": False}])

if __name__ == "__main__":
    unittest.main()
