---
layout: post
title: "Summing for fun"
summary: "How to sum doubles in Java, 10 versions"
category: development
tags: [java]
---

Selection processes for software developers can get very
colorful. Sometimes, lots of weird stuff unrelated with the actual job
get asked by people that can't tell apart code from magic spells.

However, what intrigues me the most are the nonsensical "technical"
questions made by allegedly technical interviewers.

Recently, some friend of mine got asked to implement in any
programming language a function summing a sequence of floating point
numbers. The catch? You should implement at least 10 versions and they
should be as different as possible.

I didn't see what they were after. You can ask for a very simple thing
like summing numbers in the spirit of [FizzBuzz][FizzBuzz], but why
asking for many different versions?

[FizzBuzz]: https://blog.codinghorror.com/why-cant-programmers-program/

The funny thing is that the job opening was related with Java
development and thanks to the accidental complexity of arrays vs
collections and the streams of Java 8 you can have many, many ways of
summing numbers. For example:

*[SummingForFun.java](https://gist.github.com/sortega/d5bc1785db97eba14d31)*

```java
package sandbox;

import java.util.Arrays;
import java.util.Collections;
import java.util.EnumSet;
import java.util.Iterator;
import java.util.List;
import java.util.Set;
import java.util.function.BiConsumer;
import java.util.function.BinaryOperator;
import java.util.function.Function;
import java.util.function.Supplier;
import java.util.stream.Collector;
import java.util.stream.Collectors;

public class SummingForFun {

    public static void main(String args[]) {
        List<Double> numbersList = Arrays.asList(1d, 3d, 5.5d);
        System.out.println(forSum(numbersList));
        System.out.println(foreachSum(numbersList));
        System.out.println(iteratorSum(numbersList));
        System.out.println(streamSum(numbersList));
        System.out.println(streamSumming(numbersList));
        System.out.println(streamReducing(numbersList));
        System.out.println(streamCollecting(numbersList));
        double[] numbersArray = new double[] { 1d, 3d, 5.5d };
        System.out.println(forSum(numbersArray));
        System.out.println(foreachSum(numbersArray));
        System.out.println(streamSum(numbersArray));
    }

    private static double forSum(List<Double> numbers) {
        double accum = 0;
        for (int i = 0; i < numbers.size(); i++) {
            accum += numbers.get(i);
        }
        return accum;
    }

    private static double foreachSum(List<Double> numbers) {
        double accum = 0;
        for (double number : numbers) {
            accum += number;
        }
        return accum;
    }

    private static double iteratorSum(List<Double> numbers) {
        double accum = 0;
        for (Iterator<Double> it = numbers.iterator(); it.hasNext(); ) {
            accum += it.next();
        }
        return accum;
    }

    private static double streamSum(List<Double> numbers) {
        return numbers.stream().mapToDouble(Double::doubleValue).sum();
    }

    private static double streamSumming(List<Double> numbers) {
        return numbers.stream().collect(Collectors.summingDouble(Double::doubleValue));
    }

    private static double streamReducing(List<Double> numbers) {
        return numbers.stream().collect(Collectors.reducing(0d, (l, r) -> l + r));
    }

    private static Double streamCollecting(List<Double> numbers) {
        return numbers.stream().collect(new Collector<Double, double[], Double>() {
            @Override
            public Supplier<double[]> supplier() {
                return () -> new double[] { 0d };
            }

            @Override
            public BiConsumer<double[], Double> accumulator() {
                return (accum, value) -> accum[0] += value;
            }

            @Override
            public BinaryOperator<double[]> combiner() {
                return (left, right) -> {
                    left[0] += right[0];
                    return left;
                };
            }

            @Override
            public Function<double[], Double> finisher() {
                return accum -> accum[0];
            }

            @Override
            public Set<Characteristics> characteristics() {
                return Collections.unmodifiableSet(EnumSet.of(
                        Characteristics.CONCURRENT,
                        Characteristics.UNORDERED
                ));
            }
        });
    }

    private static double forSum(double[] numbers) {
        double accum = 0;
        for (int i = 0; i < numbers.length; i++) {
            accum += numbers[i];
        }
        return accum;
    }

    private static double foreachSum(double[] numbers) {
        double accum = 0;
        for (double number : numbers) {
            accum += number;
        }
        return accum;
    }

    private static double streamSum(double[] numbers) {
        return Arrays.stream(numbers).sum();
    }
}
```

I wonder if, after all, this was deliberate... 
