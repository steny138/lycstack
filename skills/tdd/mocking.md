# When to mock

Mock only at **system boundaries**:

- External APIs (payment, email)
- Databases, when a test database is impractical
- Time and randomness
- The file system, when a temp directory is impractical

Everything you control (your own modules, internal collaborators) runs for real.

## Designing boundaries for mocking

**Inject dependencies.** Pass the external client in rather than constructing it inside:

```typescript
// Mockable
function processPayment(order, paymentClient) {
  return paymentClient.charge(order.total);
}

// Hard to mock
function processPayment(order) {
  const client = new StripeClient(process.env.STRIPE_KEY);
  return client.charge(order.total);
}
```

**Prefer SDK-style interfaces over a generic fetcher.** One function per external operation:

```typescript
// Each function mocks independently
const api = {
  getUser: (id) => fetch(`/users/${id}`),
  getOrders: (userId) => fetch(`/users/${userId}/orders`),
  createOrder: (data) => fetch("/orders", { method: "POST", body: data }),
};

// A mock of this needs conditional logic
const api = {
  fetch: (endpoint, options) => fetch(endpoint, options),
};
```

Each mock then returns one shape, test setup has no branching, the endpoints a test exercises are visible, and types hold per endpoint.
