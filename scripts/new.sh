#!/usr/bin/env bash
set -euo pipefail
[[ ${ID:?} =~ ^[0-9]{2}$ && ${SLUG:?} =~ ^[a-z0-9-]+$ ]]
if compgen -G "lessons/$ID-*" >/dev/null; then echo 'Duplicate ID'; exit 1; fi
dir=lessons/$ID-$SLUG
mkdir "$dir"
jq --arg id "$ID" --arg title "$SLUG" '
  .deps=[]|.inline=[]|.observe=[1]|.recap=[1]|.diagram=""|.id=$id|.title=$title|.steps=[""]|
  .zh={title:"",steps:[""],sections:[{inventory:{title:"",before:"",after:""}}],shortcut:{},production:"",plan:"",intro:"",finish:"",why:[""],expected:[""],questions:["",""],body:[""],hints:{"1":"",environment:.zh.hints.environment}}|
  .en={sections:[{inventory:{title:"",before:"",after:""}}],shortcut:{},production:"",plan:"",intro:"",finish:"",why:[""],expected:[""],questions:["",""],body:[""],hints:{"1":"",environment:.en.hints.environment}}' lessons/01-introduction/course.json > "$dir/course.json"
printf '# @inventory\nkubectl get nodes\n' > "$dir/1.sh"
echo "Edit $dir and add assertions in scripts/check.sh"
