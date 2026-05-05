# 📝 Markdown Transpiler

*A Functional Markdown → HTML Converter in Haskell*

---

## 🚀 Overview

This project implements a **Markdown to HTML transpiler** using **pure functional programming in Haskell**.

It parses Markdown into an **Abstract Syntax Tree (AST)** and converts it into valid, structured HTML that can be rendered in a browser.

The system demonstrates how **parser combinators and functional design patterns** can be used to process complex, structured text.

---

## 🧠 Core Concept

The pipeline:

```id="astflow"
Markdown → Parser → AST → HTML Generator → Web Output
```

* Input Markdown is parsed into an **Algebraic Data Type (ADT)**
* The ADT is transformed into **properly structured HTML**
* Output is rendered through a frontend interface

---

## ✨ Features

### 🧩 Markdown Parsing (Part A)

Supports a rich subset of Markdown:

* ✍️ Text modifiers:

  * *Italic*, **Bold**, ~~Strikethrough~~
  * Inline code
  * Links
  * Footnotes

* 🧱 Structural elements:

  * Headings (multiple levels + alternative syntax)
  * Blockquotes
  * Code blocks (with optional language support)
  * Ordered lists (including nested lists)
  * Tables

* 🖼️ Images with alt text and captions

* 📌 Footnote references

---

### 🌐 HTML Generation (Part B)

* Converts AST → valid HTML
* Produces a **fully structured HTML document**:

  * `<html>`, `<head>`, `<body>`
* Proper indentation reflecting DOM hierarchy
* Accurate mapping of Markdown → HTML tags

---

### ⚙️ Interactive Features (Part C)

* Live Markdown editor (frontend integration)
* Real-time conversion via backend
* Save generated HTML with timestamp
* Customisable page title

---

### 🚀 Extensions (Advanced)

* Additional parsing features
* Improved validation and edge case handling
* Enhanced UI interaction

---

## 🏗️ Architecture

### Functional Design Principles

* Pure functions
* Immutable data structures
* Composable parser combinators
* Strong type system

### Key Components

* **Parser**

  * Built using combinators
  * Converts Markdown → ADT

* **ADT (Abstract Syntax Tree)**

  * Represents structured document

* **Renderer**

  * Converts ADT → HTML

---

## 🛠️ Tech Stack

* Haskell
* Parser combinators
* Functional programming (Functor, Applicative, Monad)
* Web frontend (for live preview)

---

## ⚙️ How to Run

### 🔧 Build & Test

```bash id="hs1"
stack build
stack test
```

---

### ▶️ Run Application

```bash id="hs2"
stack exec main
```

---

### 🌐 Run with Frontend

```bash id="hs3"
npm run dev
```

---

## 📂 Project Highlights

* Strong use of **Algebraic Data Types (ADT)**
* Clean separation between parsing and rendering
* Functional composition for complex transformations
* Robust handling of structured text

---

## 🧪 Testing

* Automated tests for parsing and HTML generation
* Designed to validate correctness across multiple Markdown cases

---

## 🎓 Academic Context

Originally developed as part of a Functional Programming assignment focused on parsing and transpilation 

The project emphasises:

* Parser design
* Functional abstraction
* Clean code architecture

---

## 🧠 Key Learnings

* Designing custom parsers using combinators
* Structuring data using ADTs
* Converting structured data into HTML
* Writing clean, composable functional code

---

## 🚀 Future Improvements

* Support full Markdown specification
* Add syntax highlighting for code blocks
* Improve error handling and validation
* Export as standalone CLI tool

---

## 👤 Author

**Ganpatth**
Functional Programming | Systems Thinking

---
