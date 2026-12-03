---
name: unslop
description: Cut AI tells from any writing, in English or Chinese.
disable-model-invocation: true
---

# Unslop

Scan the text for the patterns below, then rewrite it. Keep the meaning and the intended tone. The work is done when every rule has been checked against every sentence.

Rule numbers are stable ids that other skills cite. A removed rule leaves a gap.

Every rule applies to any language unless it is marked _English only_. For Chinese prose, apply each rule to its Chinese counterpart; the quoted Chinese phrases are examples of what to hunt.

3. No trailing clause that adds no fact: English "-ing" tails ("highlighting...", "ensuring..."), Chinese 「進而確保…」「藉此凸顯…」.
5. No vague attributions ("experts believe", 「業界普遍認為」). Name the source or delete the claim.
7. No AI vocabulary. English: additionally, crucial, delve, enhance, foster, landscape, pivotal, showcase, testament, underscore, vibrant. Chinese: 「至關重要」「深入探討」「賦能」「助力」「打造」「彰顯」.
8. Say "is" or "has", not "serves as", "stands as", "boasts", "features". In Chinese, say 「是」「有」, not 「扮演著…的角色」「作為…而存在」.
9. No "not just X, but Y" (「不僅…更…」). State the point.
10. Group ideas by their real count, not in forced threes.
11. One name per thing. Repeat it.
12. Use "from X to Y" (「從…到…」) only when X and Y sit on a real scale.
13. No dashes used as dashes: em dash, en dash, a hyphen in their place, or Chinese 「——」. No parentheses in their place either. Use a period or a comma.
14. A colon goes before a list or an example, never mid-sentence as a connector.
15. Leave proper nouns and acronyms in plain text; bold is not a label for names.
16. No bold label and colon that restates its line ("**Performance:** Performance improved..."). A bold lead-in that ends in a period and adds new detail is fine.
17. Sentence case headings. _English only._
18. No decorative emojis.
19. Straight quotes. _English only_; Chinese keeps its full-width punctuation.
20. No chatbot phrases ("I hope this helps!", "Let me know if...", 「希望對你有幫助」「如有任何問題歡迎提出」).
22. Respond directly, with no praise or agreement opener ("Great question!", 「好問題！」).
23. Cut filler. "In order to" becomes "to". Delete "it is important to note that", 「值得注意的是」「需要指出的是」.
24. One hedge at most: "may" (「可能」).
25. When a conclusion is needed, end on a specific fact or plan.
26. Use the concrete word instead of an abstract metaphor noun. English: substrate, wedge, vector, nexus, primitive, harness, surface, scaffolding, paradigm, ratchet, north star, flywheel. Chinese: 「抓手」「底層邏輯」「閉環」「護城河」「飛輪」.
27. Say what it does, not how it feels. Name the mechanism or the number. Cut a sentence that could appear unchanged in another project's docs.
28. One idea per sentence. Split a sentence the reader has to reread.
29. Active voice. Name the actor unless it is unknown or does not matter. In Chinese, drop needless 「被」.
30. Cut adverbs or use a stronger verb. Give the number.
31. Use the plain word: "use", not "utilize" or "leverage"; 「用」, not 「運用」「利用」 when 「用」 says it.
32. Use the literal phrase where one exists, not a metaphor, aphorism, personified code, or figurative verb.
33. Write whole sentences with their verbs. Spell out arrows and abbreviations. Keep the articles. _The article clause is English only._
