"""Generates the game art with Krea 2 Turbo in a local ComfyUI.

    python art/generate.py                     # everything still missing
    python art/generate.py case_001 medal_cafe # only names starting with these

Pictures go to art/masters/, which is not in git. Delete one to remake it.
Set COMFYUI_URL when ComfyUI does not run on its default address.
"""

import json
import os
import sys
import time
import urllib.parse
import urllib.request
from pathlib import Path

from prompts import all_jobs

URL = os.environ.get("COMFYUI_URL", "http://127.0.0.1:8188")
MODEL = os.environ.get("KREA_MODEL", "krea2_turbo_fp8_scaled.safetensors")
MASTERS = Path(__file__).parent / "masters"


def node(kind, **inputs):
    return {"class_type": kind, "inputs": inputs}


def workflow(name, size, seed, prompt):
    return {
        "model": node("UNETLoader", unet_name=MODEL, weight_dtype="default"),
        "clip": node("CLIPLoader", clip_name="qwen3vl_4b_fp8_scaled.safetensors",
                     type="krea2", device="default"),
        "vae": node("VAELoader", vae_name="qwen_image_vae.safetensors"),
        "positive": node("CLIPTextEncode", clip=["clip", 0], text=prompt),
        "negative": node("ConditioningZeroOut", conditioning=["positive", 0]),
        "latent": node("EmptyLatentImage", width=size[0], height=size[1],
                       batch_size=1),
        "sample": node("KSampler", model=["model", 0], positive=["positive", 0],
                       negative=["negative", 0], latent_image=["latent", 0],
                       seed=seed, steps=8, cfg=1, sampler_name="euler",
                       scheduler="simple", denoise=1),
        "decode": node("VAEDecode", samples=["sample", 0], vae=["vae", 0]),
        "save": node("SaveImage", images=["decode", 0], filename_prefix=name),
    }


def call(path, body=None):
    request = urllib.request.Request(
        URL + path,
        json.dumps(body).encode() if body else None,
        {"Content-Type": "application/json"},
    )
    with urllib.request.urlopen(request) as response:
        return response.read()


def main(prefixes):
    MASTERS.mkdir(exist_ok=True)
    jobs = [
        job for job in all_jobs()
        if (not prefixes or job[0].startswith(tuple(prefixes)))
        and not (MASTERS / f"{job[0]}.png").exists()
    ]
    queued = [
        (job[0], json.loads(call("/prompt", {"prompt": workflow(*job)})))
        for job in jobs
    ]
    for name, reply in queued:
        prompt_id = reply["prompt_id"]
        while prompt_id not in (history := json.loads(call(f"/history/{prompt_id}"))):
            time.sleep(1)
        result = history[prompt_id]
        if result["status"]["status_str"] != "success":
            sys.exit(f"{name} failed: {result['status']}")
        image = result["outputs"]["save"]["images"][0]
        query = urllib.parse.urlencode(image)
        (MASTERS / f"{name}.png").write_bytes(call(f"/view?{query}"))
        print(name, flush=True)


if __name__ == "__main__":
    main(sys.argv[1:])
