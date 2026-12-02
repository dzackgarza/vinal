[private]
test-commit:
    @just -f ~/ai-review-ci/justfiles/python.just -d . test-commit

[private]
test-push:
    @just -f ~/ai-review-ci/justfiles/python.just -d . test-push
