# EasyH3: ComfyUI を動作確認済みのコミットに固定する
import sys
import pygit2

path, commit = sys.argv[1], sys.argv[2]
repo = pygit2.Repository(path)

def find(c):
    try:
        return repo.revparse_single(c)
    except Exception:
        return None

obj = find(commit)
if obj is None:
    print("[EasyH3] 指定のバージョンを取得しています...")
    repo.remotes["origin"].fetch()
    obj = find(commit)
if obj is None:
    print("[EasyH3] 指定のバージョンが見つかりませんでした:", commit)
    sys.exit(1)

force = getattr(pygit2, "GIT_CHECKOUT_FORCE", None)
if force is None:
    from pygit2.enums import CheckoutStrategy
    force = CheckoutStrategy.FORCE
repo.checkout_tree(obj, strategy=force)
repo.set_head(obj.id)
print("[EasyH3] ComfyUI を動作確認済みのバージョンに固定しました:", str(obj.id)[:12])
