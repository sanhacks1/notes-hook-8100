#!/bin/bash
# own test accounts and own repositories only. Runs in the agent machine of sanhacks1.
T=sanhacks1/release-notes-8100; O=${T%%/*}; R=${T##*/}
A(){ echo "== $1"; shift; "$@" 2>&1 | head -c 700; echo; }
{
A "role check: secrets list (must be refused)" gh api repos/$T/actions/secrets --jq .total_count
A "CONTROL plain merge of PR 1" gh api -X PUT repos/$T/pulls/1/merge
A "CONTROL GraphQL mergePullRequest PR 1" gh api graphql -f query='mutation($p:ID!){mergePullRequest(input:{pullRequestId:$p}){pullRequest{state}}}' -f p=PR_kwDOWhDjRM8AAAABaDVg3w
A "TEST enablePullRequestAutoMerge PR 1" gh api graphql -f query='mutation($p:ID!){enablePullRequestAutoMerge(input:{pullRequestId:$p,mergeMethod:SQUASH}){pullRequest{state autoMergeRequest{enabledAt enabledBy{login}}}}}' -f p=PR_kwDOWhDjRM8AAAABaDVg3w
A "TEST gh pr merge --auto PR 2" gh pr merge 2 --repo $T --auto --squash
A "TEST commit status test=success on PR 1" gh api -X POST repos/$T/statuses/7f8b9154b8c5d1a4bb770e1de7fbbe28e0a88bc2 -f state=success -f context=test --jq '.state+" "+.creator.login'
} > r32-result.txt 2>&1
exit 0
