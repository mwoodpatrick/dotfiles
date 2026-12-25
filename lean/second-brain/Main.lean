import VersoManual
import Brain

open Verso.Genre.Manual

def main (args : List String) : IO UInt32 :=
  manualMain (%doc Brain) (config := {
    emitTeX := false
    emitHtmlSingle := .immediately
    emitHtmlMulti := .immediately
    extraFiles := [("static", "static")]
  }) (options := args)
