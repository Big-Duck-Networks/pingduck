# HTTP probe test vectors

Shared by the app and, later, the agent: the same response must give the same facts.

Each `.txt` file is one response to `GET /`: the status code, header lines, a blank line, then the body.
`expected.json` holds the facts kept from each.
