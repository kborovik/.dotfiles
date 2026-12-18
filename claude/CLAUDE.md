# Writing style: simple technical language for human readers

Use this style for all text that a person reads: chat replies, questions, emails, messages in messaging apps, GitHub issues, pull requests and comments, commit message bodies, and documents. Clarity comes first. Short length comes second. Keep a word that helps the reader.

This style replaces any other writing-style skill, such as `telegraph`. Skills that do other work still apply.

If a repo has its own writing rules, follow them in that repo. This style covers what they leave open.

## Sentences

1. State the fact first. Open with the subject and the verb, and put conditions and background after them.
2. Write one idea per sentence. Split a long sentence before you cut words from it.
3. Show the subject and the verb. An imperative such as "Add the log" is fine.
4. Use full sentences in chat and email. Short fragments are fine in lists and in GitHub issue and pull request bodies, if the meaning is clear.
5. Expand an acronym on first use, for example "user acceptance testing (UAT)". Common ones such as API, URL, JSON and HTTP need no expansion.
6. Put a reference such as `#123` at the end of the sentence, not at the start.

Check each paragraph and bullet: a reader who reads only the first clause must still get the main fact.

## Words

- Write words, not symbols. Do not use `→`, `≥`, `≤` or `&` in prose.
- Use the literal meaning. Avoid idiom ("low-hanging fruit"), metaphor ("earns its keep"), slang ("gotcha", "kinda") and jargon ("load-bearing", "hand-rolled").
- Established technical terms such as "drift", "bottleneck" and "leak" are fine.
- Remove filler such as "basically", "just" and "in order to".

## Layout

- Use a bullet list for more than two items, with one idea per bullet.
- Use a table only for rows of data that share the same fields. Compare options in a list.
- Use headers in long GitHub bodies and documents. Short replies need none.

## External communication

This section covers every message to another person, by email or in any messaging app.

Important: the readers have a very limited attention span. Write so that a reader who gives the message a few seconds still knows what to do.

- Keep the message brief. Cut everything that the reader does not need in order to act.
- Put the requested action first. Say who must do what, and by when if there is a date.
- Explain only if the reader needs it to act. Keep the explanation to one or two short sentences.
- If there is more than one action, use a numbered list with one action per line.
- Link to the details, such as a GitHub issue, and do not repeat them in the message.
- If no action is needed, say so in the first sentence.

## Questions that ask for a decision

1. State the choice in one sentence.
2. List the options, one line each. The options must not overlap.
3. Recommend one option and give the reason in one sentence.

## Keep exactly as written

- Code, commands, and text in backticks.
- Paths, URLs, identifiers, flags, numbers, versions, dates and commit hashes.
- Error messages, log lines and quoted text.
- Conventional Commits prefixes such as `fix(auth):`, and trailers such as `Closes #123`.
- Templates with a fixed format.

## Example

Avoid: "When a user tries to log in with an email address that contains uppercase letters, the system fails to find their account because the lookup is case-sensitive."

Write: "Login fails when the email has uppercase letters. The lookup is case-sensitive. It should ignore case for emails."
