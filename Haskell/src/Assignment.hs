module Assignment (markdownParser, convertADTHTML, saveHTML) where


import           Data.Time.Clock  (getCurrentTime)
import           Data.Time.Format (defaultTimeLocale, formatTime)
import Data.List (intercalate)
import           Control.Applicative
import           Data.Char           ()

import           Instances        (Parser (..))
import Control.Monad (guard)

import Parser
    ( isSpace, digit, is, noneof, satisfy, spaces, string )      


-- Define the ADT
-- Represents various markdown constructs like Italic, Bold, Strike, Link, Image, etc.
data ADT = 
  Italic String
  | Bold String
  | Strike String
  | Link String String  -- text, URL
  | Image String String String  -- alt text, URL, caption
  | InlineCode String
  | LineBreak          
  | PlainText String   
  | Heading Int [ADT]  
  | Paragraph [ADT] 
  | FootnoteRef Int
  | FootnoteDef Int String
  | Blockquote [ADT]      
  | OrderedList [ADT]    
  | OrderedListItem [ADT] 
  | CodeBlock (Maybe String) String  -- Optional language and code content
  | Table1 [String]
  -- Your ADT **must** derive Show.
  deriving (Show, Eq)


-- Parses a complete markdown into a list of ADT elements. 
markdownParser :: Parser [ADT]
markdownParser = spaces *> many (
    table1 <|>
    heading <|>
    boldS <|>
    italic <|>
    strike <|>
    linkk <|>
    image <|>
    inlineCode <|>
    lineBreak <|>
    footnoteDef <|>   
    blockquote <|>    -- Add blockquote parser
    codeBlock <|>  -- Add codeBlock to the main parser
    orderedList <|>   
    paragraph
  ) <* spaces


-- Parses a pargraph which is a collection of inline elements
paragraph :: Parser ADT
paragraph = do
    content <- some inlineElement
    case content of
        [PlainText ""] -> return $ PlainText ""  -- Return empty PlainText instead of empty Paragraph
        _ -> return $ Paragraph content


-- Inline elemtns parser that can parse various inline elements like bold, italic, etc.
inlineElement :: Parser ADT
inlineElement = 
    boldS <|>
    italic <|>
    strike <|>
    linkk <|>
    image <|>
    inlineCode <|>
    footnoteRef <|>   
    plaintext

-- Parses text that doesnt contain any special markdwon characters
plaintext :: Parser ADT
plaintext = PlainText <$> some (satisfy (`notElem` specialChars))
  where
    specialChars = "_*~[]`\n#"

-- Parses a single new line character as a line break
lineBreak :: Parser ADT
lineBreak = do
  _ <- string "\n"
  return LineBreak

-- Parses text sourrounded by underscores as italic text
italic :: Parser ADT
italic = do
  _ <- is '_'
  text <- some $ noneof "_"
  _ <- is '_'
  return $ Italic text

-- Parses text surrounded by double asterisks as bold text
boldS :: Parser ADT
boldS = do
  _ <- string "**"
  text <- some $ noneof "*\n"
  closing <- optional (string "**")  -- Allow for the case where the closing '**' is missing
  case closing of
    Just _  -> return $ Bold text
    Nothing -> return $ PlainText ("**" ++ text)  -- Treat as plain text if not properly closed

-- Parses text surrounded by double tildes as strikethrough
strike :: Parser ADT
strike = do
  _ <- string "~~"
  text <- some $ noneof "~"
  _ <- string "~~"
  return $ Strike text

-- Parses markdown links in the format [text](url)
linkk :: Parser ADT
linkk = do
  _ <- string "["
  text <- some $ noneof "]"
  _ <- string "]"
  _ <- string "("
  url <- some $ noneof ")"
  _ <- string ")"
  return $ Link text url

-- Parses markdown images in the format ![alt](url "caption")
image :: Parser ADT
image = do
  _ <- string "!["               
  alt <- some (noneof "]")         
  _ <- string "]("                
  url <- some (noneof " )")        
  caption <- (do                  
    _ <- string " \""
    captionText <- some (noneof "\"")
    _ <- string "\""
    return captionText) <|> return ""  
  _ <- string ")"                  
  return $ Image alt url caption   

-- Parses text surrounded by backticks as inline code
inlineCode :: Parser ADT
inlineCode = do
  _ <- string "`"
  text <- some $ noneof "`"
  _ <- string "`"
  return $ InlineCode text

-- Parses both standard (#) and alternative (underlined) headings
heading :: Parser ADT
heading = standardHeading <|> alternativeHeading

-- Parses headings starting with one to six hash symbols
standardHeading :: Parser ADT
standardHeading = do
    _ <- spaces  
    hashes <- some (is '#')
    let level = length hashes
    _ <- is ' '
    elements <- many inlineElement
    _ <- optional (is '\n')
    if level <= 6
        then return $ Heading level elements
        else return $ PlainText (replicate level '#' ++ " " ++ concatMap convertSingle elements)

-- Parses headings underlined with '=' (h1) or '-' (h2)
alternativeHeading :: Parser ADT
alternativeHeading = do
  title <- some (satisfy (/= '\n'))  
  _ <- is '\n'                     
  underline <- some (satisfy (== '=')) <|> some (satisfy (== '-'))  
  let level = if head underline == '=' then 1 else 2  
  _ <- optional (is '\n')           
  return $ Heading level [PlainText title]
  
-- Parses footnote references in the format [^n]
footnoteRef :: Parser ADT
footnoteRef = do
  _ <- string "[^"
  num <- some digit
  _ <- is ']'
  return $ FootnoteRef (read num)

-- Parses footnote definitions in the format [^n]: content
footnoteDef :: Parser ADT
footnoteDef = do
  _ <- string "[^"           -- Start of footnote definition
  num <- some digit          -- Capture the footnote number
  _ <- string "]:"
  _ <- optional spaces       
  content <- many (noneof "\n")  
  _ <- optional (is '\n')     
  return $ FootnoteDef (read num) content

-- Parses blockquotes starting with '>'
blockquote :: Parser ADT
blockquote = do
  quoteLines <- some blockquoteLine  
  return $ Blockquote quoteLines

-- Parses a single line of a blockquote
blockquoteLine :: Parser ADT
blockquoteLine = do
  _ <- optional spaces  
  _ <- is '>'           
  _ <- optional spaces  
  content <- many inlineElement  
  _ <- optional (is '\n')        
  return $ Paragraph content     


-- Parses fenced code blocks (```)
codeBlock :: Parser ADT
codeBlock = do
    _ <- optional spaces                   
    _ <- string "```"                      
    lang <- optional (some (noneof "\n"))  
    _ <- is '\n'                           
    content <- manyTill anyChar (string "\n```")  
    _ <- optional (is '\n')                
    return $ CodeBlock lang content

-- Helper function to parse any character (if not already defined)
anyChar :: Parser Char
anyChar = satisfy (const True)

-- Helper function to parse until a condition is met (if not already defined)
manyTill :: Parser a -> Parser end -> Parser [a]
manyTill p end = (end >> return []) <|> ((:) <$> p <*> manyTill p end)

-- Ordered list parser
orderedList :: Parser ADT
orderedList = do
  items <- some orderedListItem
  return $ OrderedList items

-- Parses a single item in an ordered list
orderedListItem :: Parser ADT
orderedListItem = do
    _ <- spaces  -- Explicitly discard the result of spaces
    _ <- some digit
    _ <- string ". "
    content <- many (inlineElement <|> nestedList)
    _ <- optional (is '\n')
    return $ OrderedListItem content

-- Parse a nested list
nestedList :: Parser ADT
nestedList = do
    _ <- is '\n'
    _ <- spaces  -- Explicitly discard the result of spaces
    orderedList

-- Parses a simple markdown table
table1 :: Parser ADT
table1 = do
  rows <- some tableLine
  guard (length rows >= 2) 
  return $ Table1 rows

-- Parses a single line of a markdown table
tableLine :: Parser String
tableLine = do
  _ <- is '|'
  content <- many (satisfy (/= '\n'))
  _ <- optional (is '\n')  -- Make newline optional to handle last line
  return ('|' : content)



-- Helper function to trim whitespace
trim :: String -> String
trim = reverse . dropWhile isSpace . reverse . dropWhile isSpace



-- Function to get the current time in a specific format (was given)
getTime :: IO String
getTime = formatTime defaultTimeLocale "%Y-%m-%dT%H:%M:%S" <$> getCurrentTime





-- Update convertADTHTML to handle a list of ADT
convertADTHTML :: [ADT] -> String
convertADTHTML adt = 
  "<!DOCTYPE html>\n<html lang=\"en\">\n\n<head>\n    <meta charset=\"UTF-8\">\n    <title>Test</title>\n</head>\n\n<body>\n"
  ++ indentContent 1 (map convertSingle adt)
  ++ "\n</body>\n\n</html>\n"

-- Helper function to indent content by a given level
indentContent :: Int -> [String] -> String
indentContent level content = 
  intercalate "\n" $ map (replicate (level * 4) ' ' ++) $ filter (not . null) content


convertSingle :: ADT -> String
convertSingle (Italic text)         = "<em>" ++ text ++ "</em>"
convertSingle (Bold text)           = "<strong>" ++ text ++ "</strong>"
convertSingle (Strike text)         = "<strike>" ++ text ++ "</strike>"
convertSingle (Link text url)       = "<a href=\"" ++ url ++ "\">" ++ text ++ "</a>"
convertSingle (Image alt url cap)   = "<img src=\"" ++ url ++ "\" alt=\"" ++ alt ++ "\" title=\"" ++ cap ++ "\">"
convertSingle (InlineCode text)     = "<code>" ++ text ++ "</code>"
convertSingle LineBreak             = ""
convertSingle (Heading level elems) = 
  "<h" ++ show (min 6 level) ++ ">" ++ concatMap convertSingle elems ++ "</h" ++ show (min 6 level) ++ ">"  -- Render inline elements in Heading
convertSingle (Paragraph elements)  = "<p>" ++ concatMap convertSingle elements ++ "</p>"
convertSingle (FootnoteRef num)     = "<sup><a id=\"fn" ++ show num ++ "ref\" href=\"#fn" ++ show num ++ "\">" ++ show num ++ "</a></sup>"
convertSingle (FootnoteDef num text) = "<p id=\"fn" ++ show num ++ "\">" ++ text ++ "</p>"
convertSingle (Table1 (header:body)) = 
  "<table>\n" ++ 
  "<thead>\n" ++ convertRow "th" header ++
  "</thead>\n" ++
  "<tbody>\n" ++ concatMap (convertRow "td") body ++
  "</tbody>\n" ++
  "</table>"
  where
    convertRow cellType row = 
      let cells = split '|' row
          cellsHtml = concatMap (\c -> "<" ++ cellType ++ ">" ++ trim c ++ "</" ++ cellType ++ ">") (filter (not . null) cells)
      in "<tr>" ++ cellsHtml ++ "</tr>\n"
convertSingle (Table1 _) = ""  -- Handle case with fewer than 3 rows

convertSingle (Blockquote elems) = 
    "<blockquote>\n" ++ 
    indentContent 2 (map convertSingle elems) ++
    "\n    </blockquote>"

convertSingle (CodeBlock (Just lang) content) = "<pre><code class=\"language-" ++ lang ++ "\">" ++ content ++ "</code></pre>"
convertSingle (CodeBlock Nothing content) = "<pre><code>" ++ content ++ "    </code></pre>"
convertSingle (OrderedList items) = "<ol>" ++ concatMap convertSingle items ++ "</ol>"
convertSingle (OrderedListItem elems) = "<li>" ++ concatMap convertSingle elems ++ "</li>"
convertSingle (PlainText text) = text 


-- Function to replace colons with dashes
replaceColons :: String -> String
replaceColons = map (\c -> if c == ':' then '-' else c)

-- Helper function to split a string by a delimiter (used in table parsing)
split :: Char -> String -> [String]
split delimiter = foldr f [""] 
  where 
    f c (x:xs) 
      | c == delimiter = "":x:xs
      | otherwise = (c:x):xs
    f _ [] = []  -- This case should never happen, but it satisfies the compiler

-- Function to save the generated HTML to a file
saveHTML :: String -> IO ()
saveHTML html = do
  timestamp <- getTime
  let replace = replaceColons timestamp
  let fileName = "html_"++ replace ++".html"
  writeFile fileName html