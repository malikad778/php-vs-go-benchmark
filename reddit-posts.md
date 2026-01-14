# Reddit Posts

---

## For r/golang

**Title:** so i finally settled the "php is fast now" argument with my coworkers

**Post:**

been arguing with the php devs at work for months. they keep saying laravel octane changed everything and php 8 is basically as fast as compiled languages now. cool story bro

so i spent my weekend building the same api in both. laravel 11 (latest everything) vs go fiber. threw 500k records in mysql - users, products, orders, the usual ecommerce stuff. made some endpoints that actually do real work - pagination, eager loading, a heavy stats endpoint that runs like 12 queries with aggregations.

results are in the screenshots. im not even gonna summarize because i dont want anyone saying i cherry picked numbers

the stats endpoint... 30 seconds in php. 1.5 in go. my coworker said i must have "misconfigured something". sure buddy

before the php defenders show up - yes im using eager loading, yes indexes exist, yes this is a proper setup not some strawman. i literally copied the laravel docs

anyway gonna send this to the group chat monday. wish me luck lol

---

## For r/PHP (r/laravel works too)

**Title:** ran some benchmarks against go, thought you guys might find this interesting (not here to hate)

**Post:**

so full disclosure i primarily write php for work, laravel specifically. pays the bills, i like it

but i was curious about the actual performance difference vs go since everyone has opinions but nobody posts real numbers. built the same api in both - laravel 11 with php 8.2 and go fiber. same mysql db with 500k records, same endpoints, same queries. tried to keep everything fair

screenshots attached. yeah go is faster, obviously. thats not surprising, its compiled. but i was kinda shocked by how much faster on the heavy endpoint - we're talking 30 seconds vs 1.5 seconds for basically the same sql

few things i learned:
- most of laravels overhead is just... being laravel? the actual eloquent queries arent that slow
- for basic crud the difference probably doesnt matter in real apps
- for cpu heavy stuff like aggregating data across multiple tables... ok yeah go absolutely destroys it

honestly still gonna use laravel for most things because i can ship features way faster. but for the few endpoints that need to be actually fast? might be worth writing those in go

anyone else running a mixed stack? curious how people handle this in production

---

## For either subreddit (shorter version)

**Title:** spent the weekend benchmarking php vs go. rip my saturday

**Post:**


