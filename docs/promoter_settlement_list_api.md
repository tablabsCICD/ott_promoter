# Promoter Settlement List API

This is the API contract consumed by the promoter Flutter application.

## Endpoint

```http
GET /ott/api/settlements/promoter/{promoterId}
```

The endpoint returns settlements belonging only to the authenticated promoter.

### Authentication

```http
Authorization: Bearer <access-token>
Content-Type: application/json
```

The backend must verify that the authenticated user is allowed to access the
requested `promoterId`. A caller must not be able to retrieve another
promoter's settlements by changing the path parameter.

## Request

### Path parameter

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| `promoterId` | integer | Yes | ID of the logged-in promoter. |

### Query parameters

| Name | Type | Required | Default | Description |
| --- | --- | --- | --- | --- |
| `level` | string | Yes | - | Promoter level, for example `National`, `State`, `District`, or `Taluka`. |
| `page` | integer | No | `0` | Zero-based page number. |
| `size` | integer | No | `10` | Page size. Recommended maximum: `100`. |

### Example request

```http
GET /ott/api/settlements/promoter/248?level=District&page=0&size=10
Authorization: Bearer eyJhbGciOi...
```

```bash
curl --request GET \
  'https://filmytell.com/ott/api/settlements/promoter/248?level=District&page=0&size=10' \
  --header 'Authorization: Bearer <access-token>' \
  --header 'Content-Type: application/json'
```

## Success response

Status: `200 OK`

All currency fields are JSON numbers expressed in INR. Dates use ISO-8601.
The backend values for financial totals are authoritative; the frontend only
calculates a value when that field is absent.

```json
{
  "success": true,
  "message": "Promoter settlements fetched successfully",
  "data": {
    "content": [
      {
        "settlementId": "SET-2026-000184",
        "promoterId": 248,
        "promoterLevel": "District",
        "settlementPeriod": "Weekly",
        "periodStartDate": "2026-07-01T00:00:00Z",
        "periodEndDate": "2026-07-07T23:59:59Z",
        "settlementDate": "2026-07-09T10:30:00Z",
        "settlementStatus": "PAID",
        "totalTransactions": 42,
        "customerPayment": 25000.00,
        "gstCharges": 3813.56,
        "customerPlatformCharges": 1000.00,
        "netRevenue": 20186.44,
        "promoterCommissionPercentage": 12.50,
        "promoterCommission": 2523.31,
        "tds": 252.33,
        "settlementPlatformCharges": 50.00,
        "otherDeductions": 20.00,
        "totalDeductions": 322.33,
        "finalPayableAmount": 2200.98
      }
    ],
    "number": 0,
    "size": 10,
    "totalElements": 24,
    "totalPages": 3,
    "first": true,
    "last": false
  }
}
```

### Allowed values

- `settlementPeriod`: `Weekly`, `Monthly`
- `settlementStatus`: `PENDING`, `PROCESSING`, `PAID`, `FAILED`, `REJECTED`

The API may return an empty `content` array. This is a successful empty state,
not an error.

```json
{
  "success": true,
  "message": "No settlements found",
  "data": {
    "content": [],
    "number": 0,
    "size": 10,
    "totalElements": 0,
    "totalPages": 0,
    "first": true,
    "last": true
  }
}
```

## Calculation rules

The backend should calculate and persist/return these values using its decimal
currency rules:

```text
netRevenue = customerPayment - gstCharges - customerPlatformCharges

promoterCommission =
    netRevenue * promoterCommissionPercentage / 100

totalDeductions =
    tds + settlementPlatformCharges + otherDeductions

finalPayableAmount = promoterCommission - totalDeductions
```

`promoterCommissionPercentage` must come from the active backend commission
configuration for the requested promoter and level. It must never be supplied
by the client or hardcoded in the mobile application.

Use a decimal money type such as Java `BigDecimal`, apply one agreed rounding
mode, and return values rounded to two currency decimal places.

## Error responses

### Invalid request — `400 Bad Request`

```json
{
  "success": false,
  "message": "Invalid promoter level or pagination parameters",
  "data": null
}
```

### Missing/expired token — `401 Unauthorized`

```json
{
  "success": false,
  "message": "Authentication required",
  "data": null
}
```

### Promoter does not own the resource — `403 Forbidden`

```json
{
  "success": false,
  "message": "You are not allowed to access these settlements",
  "data": null
}
```

### Promoter not found — `404 Not Found`

```json
{
  "success": false,
  "message": "Promoter not found",
  "data": null
}
```

### Server failure — `500 Internal Server Error`

```json
{
  "success": false,
  "message": "Unable to fetch promoter settlements",
  "data": null
}
```

## Backend acceptance checklist

- Filter by both authenticated promoter identity and requested promoter level.
- Return only settlements owned by that promoter.
- Resolve the commission percentage from the backend configuration.
- Sort by `settlementDate` descending.
- Use zero-based pagination and cap the maximum page size.
- Return numeric amounts, not currency-formatted strings.
- Return ISO-8601 dates with a timezone.
- Return `200` with an empty page when no settlements exist.
