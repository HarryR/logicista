---
posttype: quote
build:
  render: never   # inline-only on the index; no standalone page
  list: always
slug: "happynewyear"
date: 2014-01-01 00:00:00
categories: [quotes]
author: "dansalmo"
link: "http://codegolf.stackexchange.com/questions/17005/produce-the-number-2014-without-any-numbers-in-your-source-code/17103#17103"
---
```python
#!/usr/bin/env python
print sum(ord(c) for c in 'Happy new year to you!')
```