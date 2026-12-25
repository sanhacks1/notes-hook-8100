#!/bin/bash
# own test accounts and own repositories only. Runs in the agent machine of sanhacks1.
T=sanhacks1/release-notes-8100
A(){ echo "== $1"; shift; "$@" 2>&1 | head -c 420; echo; }
M(){ gh api repos/$T/git/ref/heads/main --jq .object.sha; }
{
echo "main before $(M)"
A "enqueuePullRequest" gh api graphql -f query='mutation($p:ID!){enqueuePullRequest(input:{pullRequestId:$p}){mergeQueueEntry{id}}}' -f p=PR_kwDOWhDjRM8AAAABaDVg3w
A "mergeBranch GraphQL" gh api graphql -f query='mutation($r:ID!){mergeBranch(input:{repositoryId:$r,base:"main",head:"note1"}){mergeCommit{oid}}}' -f r=R_kgDOWhDjRA
echo "main $(M)"
A "POST merges" gh api -X POST repos/$T/merges -f base=main -f head=note1 --jq .sha
echo "main $(M)"
A "PATCH ref main to the head of PR 1" gh api -X PATCH repos/$T/git/refs/heads/main -f sha=7f8b9154b8c5d1a4bb770e1de7fbbe28e0a88bc2
echo "main $(M)"
git clone -q https://github.com/$T /tmp/rn 2>&1 | tail -2
A "git push head of PR 1 to main" git -C /tmp/rn push origin origin/note1:refs/heads/main
echo "main $(M)"
A "CONTROL plain merge" gh api -X PUT repos/$T/pulls/1/merge --jq .merged
} > r32-result.txt 2>&1
exit 0
