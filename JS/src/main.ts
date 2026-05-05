import { fromEvent, merge, of } from "rxjs";
import { map, mergeScan, first, tap, mergeWith } from "rxjs/operators";
import { ajax } from "rxjs/ajax";
import { type Observable } from "rxjs";
import { State } from "./types";

import hljs from "highlight.js/lib/core";

import javascript from "highlight.js/lib/languages/javascript";
import python from "highlight.js/lib/languages/python";
import haskell from "highlight.js/lib/languages/haskell";

// Load the languages from the unit for syntax highlighting!
hljs.registerLanguage("javascript", javascript);
hljs.registerLanguage("python", python);
hljs.registerLanguage("haskell", haskell);

const markdownInput = document.getElementById(
    "markdown-input",
) as HTMLTextAreaElement;
const checkbox = document.querySelector('input[name="checkbox"]')!;
const saveButton = document.getElementById("save-button")!;
const titleInput = document.getElementById("title-input") as HTMLInputElement;

type Action = (_: State) => State;

const resetState: Action = (s) => {
    return { ...s, save: false };
};

const compose =
    <T, U>(g: (_: T) => U) =>
    <V>(f: (_: U) => V) =>
    (t: T): V =>
        f(g(t));

// Create an Observable for keyboard input events
const input$: Observable<Action> = fromEvent<KeyboardEvent>(
    markdownInput,
    "input",
).pipe(
    map((event) => (event.target as HTMLInputElement).value),
    mergeWith(of(markdownInput.value)),
    map((value) => (s) => ({ ...s, markdown: value })),
);

const checkboxStream$: Observable<Action> = fromEvent(checkbox, "change").pipe(
    map((event) => (event.target as HTMLInputElement).checked),
    map((value) => (s) => ({ ...s, renderHTML: value })),
);
// We change the state of save1 to true when the save button is clicked
const saveStream$: Observable<Action> = fromEvent(saveButton, "click").pipe(
    map((event) => (event.target as HTMLInputElement).value),
    map((value) => (s) => ({ ...s, save1: true })),
);
// Create an Observable for title input events
const titleStream$: Observable<Action> = fromEvent(titleInput, "input").pipe(
    map((event) => (event.target as HTMLInputElement).value),
    map((value) => (s) => ({ ...s, title: value })),
);

function getHTML(s: State): Observable<State> {
    // Get the HTML as a stream
    return ajax<{ html: string }>({
        url: "/api/convertMD",
        method: "POST",
        headers: {
            "Content-Type": "application/x-www-form-urlencoded",
        },
        body: s.markdown,
    }).pipe(
        map((response) => response.response), // Extracting the response data
        map((data) => {
            return {
                ...s,
                HTML: data.html,
            };
        }),
        first(),
    );
}

const initialState: State = {
    markdown: "",
    HTML: "",
    renderHTML: true,
    save: false,
    save1: false,
    title: "Converted Markdown",
    trial: "",
};

// Function to send the HTML and title to the backend for saving
function saveHTML(state: State) {
    const parser = new DOMParser();
    const doc = parser.parseFromString(state.HTML, "text/html");
    const bodyContent = doc.body.innerHTML.trim(); // Get everything inside <body>
    //console.log(bodyContent)
    // Create the custom HTML structure
    const customHTML = `
<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <title>${state.title}</title>
</head>

<body>
    ${bodyContent}
</body>

</html>`;

    ajax({
        url: "/api/saveHTML",
        method: "POST",
        headers: {
            "Content-Type": "application/json",
        },
        body: customHTML,
    }).subscribe({
        next: () => console.log("HTML saved successfully"),
        error: (err) => console.error("Error saving HTML:", err),
    });
}

function main() {
    // Subscribe to the input Observable to listen for changes
    const subscription = merge(input$, checkboxStream$, saveStream$, titleStream$)
        .pipe(
            map((reducer: Action) => {
                // Reset Some variables in the state in every tick
                const newReducer = compose(reducer)(resetState);
                return newReducer;
            }),
            mergeScan((acc: State, reducer: Action) => {
                const newState = reducer(acc);
                //console.log(newState);
                // If the save1 is true, save the HTML
                if (newState.save1) {
                    //console.log("Saving HTML");
                    saveHTML(newState);
                    // Reset the save state after saving
                    return getHTML({ ...newState, save1: false });
                }
                
                // getHTML returns an observable of length one
                // so we `scan` and merge the result of getHTML in to our stream
                return getHTML(newState);

            }, initialState),
        )
        .subscribe((value) => {
            const htmlOutput = document.getElementById("html-output") as HTMLTextAreaElement | null;
            const htmlRender = document.getElementById("html-render");
            if (htmlOutput) {
                htmlOutput.innerHTML = "";
                htmlOutput.textContent = "";
                htmlOutput.textContent = value.HTML;
                htmlOutput.value = value.HTML;
            }
            if (htmlRender) {
                htmlRender.innerHTML = "";
                htmlRender.textContent = "";
                const highlight =
                    '<link rel="stylesheet" href="https://unpkg.com/@highlightjs/cdn-assets@11.3.1/styles/default.min.css" />';
                htmlRender.innerHTML = highlight + value.HTML;
                const blocks = htmlRender.querySelectorAll("pre code");
                blocks.forEach((block) => 
                    hljs.highlightElement(block as HTMLElement),
                );
                
            }
        });
}
if (typeof window !== "undefined") {
    window.onload = function () {
        main();
    };
}