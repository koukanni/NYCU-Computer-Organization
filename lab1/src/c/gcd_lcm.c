#include <stdio.h>

int gcd(int a, int b) {
  while (b > 0) {
    const int t = a % b;
    a = b;
    b = t;
  }
  return a;
}

int lcm(int a, int b) {
  return a / gcd(a, b) * b;
}

int main() {
    // DO NOT modify this section
  int n1, n2;
  printf("Please enter the first number: ");
  scanf("%d", &n1);
  printf("Please enter the second number: ");
  scanf("%d", &n2);

  printf("%d %d\n", gcd(n1, n2), lcm(n1, n2));

  return 0;
}
