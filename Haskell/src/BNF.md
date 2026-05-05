```BNF
<Markdown> ::= <Element> | <Element> <Markdown>
<Element> ::= <Heading> | <Paragraph> | <Blockquote> | <CodeBlock> | <OrderedList> | <Table> | <Image> | <FootnoteReference>

<Heading> ::= <H1> | <H2> | <H3> | <H4> | <H5> | <H6> | <AltH1> | <AltH2>
<H1> ::= '#' <Space> <Text> <Newline>
<H2> ::= '##' <Space> <Text> <Newline>
<H3> ::= '###' <Space> <Text> <Newline>
<H4> ::= '####' <Space> <Text> <Newline>
<H5> ::= '#####' <Space> <Text> <Newline>
<H6> ::= '######' <Space> <Text> <Newline>
<AltH1> ::= <Text> <Newline> '=' <Equals> <Newline>
<AltH2> ::= <Text> <Newline> '-' <Dashes> <Newline>

<Paragraph> ::= <Text> <Newline>

<Blockquote> ::= '>' <Space> <Text> <Newline>

<CodeBlock> ::= '```' <OptionalLanguage> <Newline> <Code> <Newline> '```' <Newline>
<OptionalLanguage> ::= <Language> | ε
<Language> ::= <Word>
<Code> ::= <AnyChar> | <AnyChar> <Code>

<OrderedList> ::= <ListItem> | <ListItem> <OrderedList>
<ListItem> ::= <Number> '.' <Space> <Text> <Newline> <OptionalSublist>
<OptionalSublist> ::= <Sublist> | ε
<Sublist> ::= <Indent> <ListItem> | <Indent> <ListItem> <Sublist>
<Indent> ::= '    '

<Table> ::= <TableHeader> <TableSeparator> <TableRows>
<TableHeader> ::= '|' <Cells> '|' <Newline>
<TableSeparator> ::= '|' <SeparatorCells> '|' <Newline>
<TableRows> ::= <TableRow> | <TableRow> <TableRows>
<TableRow> ::= '|' <Cells> '|' <Newline>
<Cells> ::= <Cell> | <Cell> '|' <Cells>
<SeparatorCells> ::= <Dashes> | <Dashes> '|' <SeparatorCells>

<Image> ::= '!' '[' <AltText> ']' '(' <URL> <Space> '"' <Caption> '"' ')' <Newline>

<FootnoteReference> ::= '[^' <Number> ']:' <Space> <Text> <Newline>

<Text> ::= <TextElement> | <TextElement> <Text>
<TextElement> ::= <Word> | <Space> | <TextModifier>
<TextModifier> ::= <Italic> | <Bold> | <Strikethrough> | <Link> | <InlineCode> | <Footnote>
<Italic> ::= '_' <NonEmptyText> '_'
<Bold> ::= '**' <NonEmptyText> '**'
<Strikethrough> ::= '~~' <NonEmptyText> '~~'
<Link> ::= '[' <Text> ']' '(' <URL> ')'
<InlineCode> ::= '`' <NonEmptyText> '`'
<Footnote> ::= '[^' <Number> ']'

<NonEmptyText> ::= <Char> | <Char> <NonEmptyText>
<Word> ::= <Char> | <Char> <Word>
<Char> ::= 'a' | 'b' | 'c' | ... | 'z' | 'A' | 'B' | 'C' | ... | 'Z' | '0' | '1' | '2' | ... | '9'
<Space> ::= ' '
<Newline> ::= '\n'
<Number> ::= <NonZeroDigit> | <NonZeroDigit> <Digits>
<NonZeroDigit> ::= '1' | '2' | '3' | '4' | '5' | '6' | '7' | '8' | '9'
<Digits> ::= <Digit> | <Digit> <Digits>
<Digit> ::= '0' | '1' | '2' | '3' | '4' | '5' | '6' | '7' | '8' | '9'
<Dashes> ::= '-' '-' '-' | '-' '-' '-' <Dashes>
<Equals> ::= '=' | '=' <Equals>
<AnyChar> ::= <Char> | <Space> | <Newline> | ...
<URL> ::= <URLChar> | <URLChar> <URL>
<URLChar> ::= <Char> | '/' | ':' | '.' | ...
<AltText> ::= <Text>
<Caption> ::= <Text>
```