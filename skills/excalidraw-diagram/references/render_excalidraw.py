"""Render Excalidraw JSON to PNG using Playwright + headless Chromium.

Usage:
    cd <excalidraw-diagram-skill-dir>/references
    uv run python render_excalidraw.py <path-to-file.excalidraw> [--output path.png] [--scale 2] [--width 1920]

First-time setup:
    cd <excalidraw-diagram-skill-dir>/references
    uv sync
    uv run playwright install chromium
"""

from __future__ import annotations

import argparse
import json
import sys
from dataclasses import dataclass
from pathlib import Path
from typing import Any


@dataclass(frozen=True)
class RenderOptions:
    """Settings needed to render an Excalidraw diagram in a browser viewport."""

    viewport_width: int
    viewport_height: int
    scale: int
    template_path: Path
    output_path: Path


def validate_excalidraw(diagram: dict) -> list[str]:
    """Validate Excalidraw JSON structure and return a list of error messages."""
    errors: list[str] = []

    if diagram.get("type") != "excalidraw":
        errors.append(f"Expected type 'excalidraw', got '{diagram.get('type')}'")

    if "elements" not in diagram:
        errors.append("Missing 'elements' array")
    elif not isinstance(diagram["elements"], list):
        errors.append("'elements' must be an array")
    elif len(diagram["elements"]) == 0:
        errors.append("'elements' array is empty — nothing to render")

    return errors


def measure_diagram_bounds(elements: list[dict]) -> tuple[float, float, float, float]:
    """Measure bounding box (min_x, min_y, max_x, max_y) across all active elements."""
    min_x = float("inf")
    min_y = float("inf")
    max_x = float("-inf")
    max_y = float("-inf")

    for element in elements:
        if element.get("isDeleted"):
            continue
        pos_x = element.get("x", 0)
        pos_y = element.get("y", 0)
        element_width = element.get("width", 0)
        element_height = element.get("height", 0)

        # For arrows/lines, points array defines the shape relative to pos_x, pos_y
        if element.get("type") in ("arrow", "line") and "points" in element:
            for point_x, point_y in element["points"]:
                min_x = min(min_x, pos_x + point_x)
                min_y = min(min_y, pos_y + point_y)
                max_x = max(max_x, pos_x + point_x)
                max_y = max(max_y, pos_y + point_y)
        else:
            min_x = min(min_x, pos_x)
            min_y = min(min_y, pos_y)
            max_x = max(max_x, pos_x + abs(element_width))
            max_y = max(max_y, pos_y + abs(element_height))

    if min_x == float("inf"):
        return (0, 0, 800, 600)

    return (min_x, min_y, max_x, max_y)


def load_and_validate_diagram(excalidraw_path: Path) -> dict:
    """Read an .excalidraw JSON file and exit with an error if it is invalid."""
    raw_text = excalidraw_path.read_text(encoding="utf-8")
    try:
        diagram = json.loads(raw_text)
    except json.JSONDecodeError as error:
        print(f"ERROR: Invalid JSON in {excalidraw_path}: {error}", file=sys.stderr)
        sys.exit(1)

    errors = validate_excalidraw(diagram)
    if errors:
        print("ERROR: Invalid Excalidraw file:", file=sys.stderr)
        for error in errors:
            print(f"  - {error}", file=sys.stderr)
        sys.exit(1)

    return diagram


def calculate_viewport_size(diagram: dict, max_width: int) -> tuple[int, int]:
    """Calculate (viewport_width, viewport_height) from element bounds plus padding."""
    active_elements = [
        element for element in diagram["elements"] if not element.get("isDeleted")
    ]
    min_x, min_y, max_x, max_y = measure_diagram_bounds(active_elements)
    padding = 80
    diagram_width = max_x - min_x + padding * 2
    diagram_height = max_y - min_y + padding * 2

    viewport_width = min(int(diagram_width), max_width)
    viewport_height = max(int(diagram_height), 600)
    return (viewport_width, viewport_height)


def open_headless_chromium(playwright_context: Any, references_dir: Path) -> Any:
    """Launch headless Chromium or exit with setup instructions if missing."""
    try:
        return playwright_context.chromium.launch(headless=True)
    except Exception as error:
        if "Executable doesn't exist" in str(error) or "browserType.launch" in str(error):
            print("ERROR: Chromium not installed for Playwright.", file=sys.stderr)
            print(
                f"Run: cd {references_dir} && uv run playwright install chromium",
                file=sys.stderr,
            )
            sys.exit(1)
        raise


def render_svg_on_page(page: Any, diagram: dict, options: RenderOptions) -> None:
    """Load the HTML template, render the diagram, and save the SVG screenshot."""
    page.goto(options.template_path.as_uri())
    page.wait_for_function("window.__moduleReady === true", timeout=30000)

    render_status = page.evaluate(
        "(diagram) => window.renderDiagram(diagram)", diagram
    )
    if not render_status or not render_status.get("success"):
        error_message = (
            render_status.get("error", "Unknown render error")
            if render_status
            else "renderDiagram returned null"
        )
        print(f"ERROR: Render failed: {error_message}", file=sys.stderr)
        sys.exit(1)

    page.wait_for_function("window.__renderComplete === true", timeout=15000)

    svg_element = page.query_selector("#root svg")
    if svg_element is None:
        print("ERROR: No SVG element found after render.", file=sys.stderr)
        sys.exit(1)

    svg_element.screenshot(path=str(options.output_path))


def capture_diagram_svg(diagram: dict, options: RenderOptions) -> None:
    """Render diagram in headless Chromium and save the SVG screenshot."""
    references_dir = Path(__file__).parent
    try:
        from playwright.sync_api import sync_playwright
    except ImportError:
        print("ERROR: playwright not installed.", file=sys.stderr)
        print(
            f"Run: cd {references_dir} && uv sync && uv run playwright install chromium",
            file=sys.stderr,
        )
        sys.exit(1)

    with sync_playwright() as playwright_context:
        browser = open_headless_chromium(playwright_context, references_dir)
        try:
            page = browser.new_page(
                viewport={
                    "width": options.viewport_width,
                    "height": options.viewport_height,
                },
                device_scale_factor=options.scale,
            )
            render_svg_on_page(page, diagram, options)
        finally:
            browser.close()


def render(
    excalidraw_path: Path,
    output_path: Path | None = None,
    scale: int = 2,
    max_width: int = 1920,
) -> Path:
    """Render an .excalidraw file to PNG and return the output PNG path."""
    diagram = load_and_validate_diagram(excalidraw_path)
    viewport_width, viewport_height = calculate_viewport_size(diagram, max_width)

    if output_path is None:
        output_path = excalidraw_path.with_suffix(".png")

    template_path = Path(__file__).parent / "render_template.html"
    if not template_path.exists():
        print(f"ERROR: Template not found at {template_path}", file=sys.stderr)
        sys.exit(1)

    options = RenderOptions(
        viewport_width=viewport_width,
        viewport_height=viewport_height,
        scale=scale,
        template_path=template_path,
        output_path=output_path,
    )
    capture_diagram_svg(diagram, options)
    return output_path


def main() -> None:
    """Parse CLI arguments and render the target .excalidraw file to PNG."""
    parser = argparse.ArgumentParser(description="Render Excalidraw JSON to PNG")
    parser.add_argument("input", type=Path, help="Path to .excalidraw JSON file")
    parser.add_argument(
        "--output",
        "-o",
        type=Path,
        default=None,
        help="Output PNG path (default: same name with .png)",
    )
    parser.add_argument(
        "--scale", "-s", type=int, default=2, help="Device scale factor (default: 2)"
    )
    parser.add_argument(
        "--width", "-w", type=int, default=1920, help="Max viewport width (default: 1920)"
    )
    args = parser.parse_args()

    if not args.input.exists():
        print(f"ERROR: File not found: {args.input}", file=sys.stderr)
        sys.exit(1)

    png_path = render(args.input, args.output, args.scale, args.width)
    print(str(png_path))


if __name__ == "__main__":
    main()
