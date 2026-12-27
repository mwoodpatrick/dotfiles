import Verso.Doc

open Verso.Doc

partial def inlineToMd {g : Genre} : Inline g → String
  | .text s           => s
  | .emph xs          => s!"*{xs.map inlineToMd |>.toList |> String.join}*"
  | .bold xs          => s!"**{xs.map inlineToMd |>.toList |> String.join}**"
  | .code s           => s!"`{s}`"
  | .math mode s      => if mode == .display then s!"$${s}$$" else s!"${s}$"
  | .linebreak _      => "\n"
  | .link xs url      => s!"[{xs.map inlineToMd |>.toList |> String.join}]({url})"
  | .image alt url    => s!"![{alt}]({url})"
  | .footnote _ xs    => xs.map inlineToMd |>.toList |> String.join
  | .concat xs        => xs.map inlineToMd |>.toList |> String.join
  | .other _ xs       => xs.map inlineToMd |>.toList |> String.join

partial def blockToMd {g : Genre} : Block g → String
  | .para xs          => (xs.map inlineToMd |>.toList |> String.join) ++ "\n\n"
  | .code s           => s!"```lean\n{s}\n```\n\n"
  | .ul items         =>
      items.map (fun item =>
        let body := item.contents.map blockToMd |>.toList |> String.join
        s!"- {body.trimAscii.toString}\n") |>.toList |> String.join |> (· ++ "\n")
  | .ol _ items       =>
      let rec go (i : Nat) : List (ListItem (Block g)) → String
        | [] => ""
        | item :: rest =>
            let body := item.contents.map blockToMd |>.toList |> String.join
            s!"{i}. {body.trimAscii.toString}\n" ++ go (i + 1) rest
      go 1 items.toList ++ "\n"
  | .dl items         =>
      items.map (fun item =>
        let term := item.term.map inlineToMd |>.toList |> String.join
        let desc := item.desc.map blockToMd |>.toList |> String.join
        s!"**{term}**\n: {desc.trimAscii.toString}\n\n") |>.toList |> String.join
  | .blockquote bs    =>
      let body := bs.map blockToMd |>.toList |> String.join
      (body.splitOn "\n" |>.map ("> " ++ ·) |> String.intercalate "\n") ++ "\n\n"
  | .concat bs        => bs.map blockToMd |>.toList |> String.join
  | .other _ bs       => bs.map blockToMd |>.toList |> String.join

partial def partToMd {g : Genre} (level : Nat := 1) (p : Part g) : String :=
  let hashes := String.ofList (List.replicate level '#')
  let title  := p.title.map inlineToMd |>.toList |> String.join
  let body   := p.content.map blockToMd |>.toList |> String.join
  let subs   := p.subParts.map (partToMd (level + 1)) |>.toList |> String.join
  s!"{hashes} {title}\n\n{body}{subs}"
