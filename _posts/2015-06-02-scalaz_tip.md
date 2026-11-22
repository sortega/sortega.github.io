---
layout: post
title: "Scalaz' tip"
author: sortega
summary: "Do you feel stupid writing conditionals in Scala which `else` value
is just `None`?"
category: tools
tags: [scala, tools]
---

Do you feel stupid writing conditionals in Scala which `else` value is just
`None`? Use [Scalaz](https://github.com/scalaz/scalaz).

*[WithScalaz.scala](https://gist.github.com/sortega/7fdcc10a9d81017834e6)*

```scala
import scalaz.syntax.std.boolean._

boolExpression.option(computingSomethingComplicated)
```

*[WithoutScalaz.scala](https://gist.github.com/sortega/7fdcc10a9d81017834e6)*

```scala
if (boolExpression) {
    Some(computingSomethingComplicated)
} else {
    None
}
```
