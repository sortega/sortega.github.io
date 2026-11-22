---
layout: post
title: "Language terseness: comparing Java and Scala"
author: sortega
summary: "Martin Odersky claims in his book *Programming in Scala* that Scala is
terser than Java..."
category: development
tags: [java, scala, fp]
---

Martin Odersky claims in his book *Programming in Scala*[^scala] that Scala is
terser than Java. Practice confirms this claim as comparable listings tend to
be a half or a third of what you need on Java (but your mileage may vary).

Let's look at an example to find out what is the cause of such a big difference.
The following code is the result of a TDD tutorial by Uncle Bob[^cc]
consisting in creating a name-inverter function able to discard honorifics
(e.g.  Mr. or Ms.), retain post-nominals and cover several border cases.  For
example, we should get `Odersky, Martin` from `Martin Odersky`.

This is the production code followed by the list of test cases:

*[NameInverter.java](https://gist.github.com/sortega/5841498)*

```java
package nameInverter;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

public class NameInverter {
  String invertName(String name) {
    if (name == null || name.length() <= 0)
      return "";
    else
      return formatName(removeHonorifics(splitNames(name)));
  }

  String formatName(List<String> names) {
    if (names.size() == 1) {
      return names.get(0);
    } else {
      return formatMultiElementName(names);
    }
  }

  String formatMultiElementName(List<String> names) {
    String postNominal = getPostNominals(names);
    String firstName = names.get(0);
    String lastName = names.get(1);
    return String.format("%s, %s %s", lastName, firstName, postNominal).trim();
  }

  String getPostNominals(List<String> names) {
    String postNominalString = "";
    if (names.size() > 2) {
      List<String> postNominals = names.subList(2, names.size());
      for (String pn : postNominals)
        postNominalString += pn + " ";
    }
    return postNominalString;
  }

  List<String> removeHonorifics(List<String> names) {
    if (names.size() > 1 && isHonorific(names.get(0)))
      names.remove(0);
    return names;
  }

  boolean isHonorific(String word) {
    return word.matches("Mr\\.|Mrs\\.");
  }

  ArrayList<String> splitNames(String name) {
    return new ArrayList<String>(Arrays.asList(name.trim().split("\\s+")));
  }
}
```

*[NameInverterTest.java](https://gist.github.com/sortega/5841498)*

```java
package nameInverter;

import org.junit.Before;
import org.junit.Test;

import static junit.framework.Assert.assertEquals;

public class NameInverterTest {
  private NameInverter nameInverter;

  @Before
  public void setup() {
    nameInverter = new NameInverter();
  }

  private void assertInverted(String originalName, String invertedName) {
    assertEquals(invertedName, nameInverter.invertName(originalName));
  }

  @Test
  public void givenNull_returnsEmptyString() throws Exception {
    assertInverted(null, "");
  }

  @Test
  public void givenEmptyString_returnEmptyString() throws Exception {
    assertInverted("", "");
  }

  @Test
  public void givenSimpleName_returnSimpleName() throws Exception {
    assertInverted("Name", "Name");
  }

  @Test
  public void givenASimpleNameWithSpaces_returnSimpleNameWithoutSpaces() throws Exception {
    assertInverted(" Name ", "Name");
  }

  @Test
  public void givenFirstLast_returnLastFirst() throws Exception {
    assertInverted("First Last", "Last, First");
  }

  @Test
  public void givenFirstLastWithExtraSpaces_returnLastFirst() throws Exception {
    assertInverted("  First  Last  ", "Last, First");
  }

  @Test
  public void ignoreHonorifics() throws Exception {
    assertInverted("Mr. First Last", "Last, First");
    assertInverted("Mrs. First Last", "Last, First");
  }

  @Test
  public void postNominals_stayAtEnd() throws Exception {
    assertInverted("First Last Sr.", "Last, First Sr.");
    assertInverted("First Last BS. Phd.", "Last, First BS. Phd.");
  }

  @Test
  public void integration() throws Exception {
    assertInverted("  Robert   Martin   III  esq.   ", "Martin, Robert III esq.");
  }
}
```

After watching the TDD tutorial and following the same practices but using
Scala and ScalaTest instead of Java and JUnit I got the following result:

*[NameInverter.scala](https://gist.github.com/sortega/5841506)*

```scala
package cleancode

object NameInverter {

  def apply(name: String): String =
    swapFirstAndLast(splitName(name).dropWhile(isHonorific)).mkString(" ")

  def swapFirstAndLast(parts: List[String]) = parts match {
    case first :: last :: postNominals => last + "," :: first :: postNominals
    case _ => parts
  }

  private def splitName(name: String) = name.trim().split("\\s+").toList

  private def isHonorific(word: String) = word.matches("Mr\\.|Ms\\.")
}
```

*[NameInverterTest.scala](https://gist.github.com/sortega/5841506)*

```scala
package cleancode

import org.scalatest.FlatSpec
import org.scalatest.matchers.MustMatchers

class NameInverterTest extends FlatSpec with MustMatchers  {

  "The name inverter" must "return empty string given an empty string" in {
    NameInverter("") must be ("")
  }

  it must "return simple names as they are" in {
    NameInverter("Name") must be ("Name")
  }

  it must "return remove extra spaces" in {
    NameInverter(" Name  ") must be ("Name")
  }

  it must "return last, first for full names" in {
    NameInverter("First Last") must be ("Last, First")
  }

  it must "ignore honorifics" in {
    NameInverter("Mr. First Last") must be("Last, First")
    NameInverter("Ms. First Last") must be("Last, First")
  }

  it must "preserve post nominals at the end" in {
    NameInverter("First Last Sr.") must be ("Last, First Sr.")
    NameInverter("First Last BS. Phd.") must be ("Last, First BS. Phd.")
  }

  it must "do all the things above for the same name" in {
    NameInverter("  Mr. Robert   Martin   III  esq.   ") must be ("Martin, Robert III esq.")
  }
}
```

Line counts meet our expectations.  This is explained in Odersky's book by
simply stating that Scala is *higher-level* than Java but, in my opinion, we
can be more precise by looking at the code from different angles:

 * In Java, it is common to pass `null` when a value is missing. That forces
   defensive code with
   [null checks all over the place](/development/2013/07/13/nullitis/) as it
   is motivated by the first test case of the Java version.  In Scala, the
   ubiquitous use of the `Option` type for this purpose makes this unnecessary.
   This removes a test case and a conditional for free!

 * Both JUnit and ScalaTest are internal DSLs with the advantage of not
   needing a different compiler than the production code and the inconvenience
   of abusing the host language syntax.  Since Scala offers lots of
   configurable syntax sugar such as implicit conversions, operators, infix
   notation and so on, the results are much more terse.  The JUnit version
   encodes each test case into a method annotated with `@Test` while ScalaTest
   leverages higher-order functions to define the test cases.

 * All exceptions are unchecked in Scala so there is no need but API
   documentation to annotate them.  This adds some noise to the JUnit version
   that needs to accept any exceptions to maximize test independence.

 * Primitives and objects are two different kinds of animals in Java, being
   the former second class citizens unable to participate on all the things
   that the latter can.  For instance, you cannot create a `List<int>` you
   should use a wrapper class for primitives, `List<Integer>`.

   More relevant to the code we are studying, primitive arrays are not part of
   the collections framework and conversions are cumbersome and wordy as you
   can see in `splitNames` (`NameInverter.java:50`).  Scala designers pushed
   for a unified class hierarchy and collection framework in which all the
   types can play all the roles.  Such uniformity promotes orthogonality and
   you need to type `toList` no matter what collection you start with. Compare
   with `new ArrayList<String>(Arrays.asList(x))`.

 * When functions are first class and you can create function literals
   cheaply and pass them as arguments, lots of common collection manipulation
   patterns can be abstracted and reused.  For example, removing the
   honorifics is implemented with a conditional that removes elements of a
   collection in the Java version. A simple `dropWhile(isHonorific)` can
   do the job in Scala.

 * Pattern matching is used in `swapFirstAndLast` (`NameInverter.scala:8`) to
   *deconstruct* the list in two ways (first-second-rest and any-other-list)
   and manipulate them accordingly.  This is very data-centric and easy to
   grasp visually (to the trained eye, as everything!).

 * Another source of verbosity in Java comes from the lack of some methods in
   their APIs.  In this case the lack of something similar to `mkString`
   forces you to write loops, using `String.format` or recurring to Apache
   Commons or Guava for alternatives.

Most of the reviewed points to the *elements of programming* as explained in
the timeless SICP[^sicp]:

> A powerful programming language is more than just a means for
> instructing a computer to perform tasks.  The language also serves as a
> framework within which we organize our ideas about processes.  Thus,
> when we describe a language, we should pay particular attention to the
> means that the language provides for combining simple ideas to form
> more complex ideas.  Every powerful language has three mechanisms for
> accomplishing this:
>
>  * "primitive expressions"  which represent the simplest entities the
>    language is concerned with,
>
>  * "means of combination" by which compound elements are built from simpler
>    ones, and
>
>  * "means of abstraction" by which compound elements can be named and
>    manipulated as units.

While Scala and Java have very similar primitive expressions their main
differences come from the available means of combination and abstraction.
Richer means of combination like higher-order functions lead to terser code
just by allowing for easier composition of more versatile modules.  Richer
means of abstraction allow for terser code as you don't need to deal with
irrelevant details such as looping a list to select some elements.

In my opinion the Java-Scala contrast is a wonderful setting for measuring the
relative merits of the functional-language features that are slowly pouring
unto the mainstream.


[^scala]: Programming in Scala, Odersky et al, Artima. [Available at Amazon.](https://www.amazon.com/Programming-Scala-Comprehensive-Step-Step/dp/0981531644)
[^cc]: *Clean Code Episode 19, Part I: Advanced TDD* <http://www.cleancoders.com/codecast/clean-code-episode-19-p1/show> The whole video series is very interesting and funny to watch!
[^sicp]: *Structure and Interpretation of Computer Programs*, Abelson, H. and Sussman, G.J. Full text for free at <https://mitpress.mit.edu/sicp/>
