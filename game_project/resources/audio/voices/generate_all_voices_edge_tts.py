"""
《阳台论道：这根烟有点狂》全角色中文配音一键免费生成脚本
特点：使用免费公开神经语音接口 edge-tts，无需注册、无需实名、无需绑卡、完全免费。
使用方法（或直接让 Antigravity 帮你跑）：
  1. pip install edge-tts
  2. python generate_all_voices_edge_tts.py
  3. 10秒内自动在 ./generated_voices/ 下按角色分类生成全部 40 条中文 MP3 语音！
"""
import asyncio
import json
import os
import edge_tts

SCRIPT_FILE = "voice_lines_script.json"
OUTPUT_ROOT = "generated_voices"

async def generate_one(text, voice, rate, pitch, out_path):
    communicate = edge_tts.Communicate(text=text, voice=voice, rate=rate, pitch=pitch)
    await communicate.save(out_path)
    print(f"[OK] {out_path}")

async def main():
    with open(SCRIPT_FILE, "r", encoding="utf-8") as f:
        data = json.load(f)
    tasks = []
    for char in data["characters"]:
        char_dir = os.path.join(OUTPUT_ROOT, char["id"])
        os.makedirs(char_dir, exist_ok=True)
        for line in char["lines"]:
            out_file = os.path.join(char_dir, f'{line["id"]}_{line["trigger"]}.mp3')
            tasks.append(generate_one(line["text"], char["voice"], char["rate"], char["pitch"], out_file))
    sem = asyncio.Semaphore(4)
    async def bounded(coro):
        async with sem:
            await coro
    await asyncio.gather(*(bounded(t) for t in tasks))
    print("\n全部 40 条人物中文语音生成完毕！可直接拖入 Unity / Cocos / Antigravity 项目。")

if __name__ == "__main__":
    asyncio.run(main())
