### What was the bug?
The API client requires a valid authentication token to make secure requests. The original implementation allowed developers to provide this token in two formats:
- as an `OAuth2Token` object
- or as a Python dictionary with a structure like:
  ```python
  {"access_token": "...", "expires_at": 0}
  ```

The bug occurred when the token was provided as a dictionary. When the client attempted to make a request, the dictionary token was not processed correctly. The code behaved as if no token had been provided.

As a result:
- the token expiration was not checked
- the token was not refreshed if expired
- the `Authorization: Bearer <token>` header was not added to the HTTP request

Because of this, any API request made using a dictionary token was sent without authentication.

### Why did it happen?
Because the `isinstance` logic only checked for an `OAuth2Token` object, passing a dictionary caused the validations to fail. The program completely bypassed the logic that checks the expiration date, skipped the refresh method, and skipped adding the authorization header.

### Why does your fix actually solve it?
The solution ensures that both supported token formats are handled correctly. If the token is provided as a dictionary, it is converted into an `OAuth2Token` object using dictionary unpacking:
```python
OAuth2Token(**self.oauth2_token)
```

This normalization step guarantees that the token is always treated as an `OAuth2Token` object internally. Once the token is converted, the existing logic for:
- checking expiration
- refreshing the token
- attaching the authorization header

By normalizing the token format early, the authentication workflow behaves consistently for both input types, and the tests pass successfully.

### What’s one realistic case / edge case your tests still don't cover?
One edge case that is not currently covered involves possible incorrect data types for the `expires_at` field. 

The `OAuth2Token` class expects `expires_at` to be an integer timestamp. For example:
```python
return int(datetime.now(tz=timezone.utc).timestamp()) >= self.expires_at
```

If a developer accidentally provides a string instead of an integer:
```python
{"access_token": "...", "expires_at": "1234567890"}
```
Python will attempt to compare an integer with a string, which results in a `TypeError`. This happens because Python's type hints are not strictly enforced at runtime. Additional validation could be added to ensure `expires_at` is always stored as an integer.