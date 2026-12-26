import '@testing-library/jest-dom/vitest';
import { render, screen, waitFor } from '@testing-library/react';
import { describe, it, expect, vi, beforeEach } from 'vitest';
import mermaid from 'mermaid';
import {
  DiagramRenderer,
  MERMAID_INIT_CONFIG,
  sanitizeMermaidSvg,
} from './components/workspace/DiagramRenderer';

describe('Mermaid Diagram Rendering Security', () => {
  beforeEach(() => {
    vi.clearAllMocks();
  });

  it('configures Mermaid with strict securityLevel and disabled htmlLabels', () => {
    expect(MERMAID_INIT_CONFIG.securityLevel).toBe('strict');
    expect(MERMAID_INIT_CONFIG.htmlLabels).toBe(false);
    expect(MERMAID_INIT_CONFIG.flowchart.htmlLabels).toBe(false);
  });

  it('renders legitimate flowchart, sequence, class, and ER diagrams safely', async () => {
    const diagrams = [
      'graph TD\n  A[Client] --> B[API]',
      'sequenceDiagram\n  User->>API: GET /projects',
      'classDiagram\n  class Project { +String name }',
      'erDiagram\n  PROJECT ||--o{ SPRINT : contains',
    ];

    for (const source of diagrams) {
      const { unmount } = render(<DiagramRenderer syntax="MERMAID" content={source} />);

      await waitFor(() => {
        const container = screen.getByTestId('mermaid-diagram-container');
        expect(container.querySelector('svg')).toBeInTheDocument();
      });

      expect(mermaid.initialize).toHaveBeenCalledWith(
        expect.objectContaining({
          securityLevel: 'strict',
          htmlLabels: false,
        })
      );
      unmount();
    }
  });

  it('handles invalid Mermaid syntax gracefully without crashing', async () => {
    vi.mocked(mermaid.render).mockRejectedValueOnce(new Error('Syntax error in text'));

    render(<DiagramRenderer syntax="MERMAID" content="graph TD\n  A -->" />);

    await waitFor(() => {
      expect(screen.getByText('Mermaid Diagram Syntax Error')).toBeInTheDocument();
      expect(screen.getByText('Syntax error in text')).toBeInTheDocument();
    });
  });

  it('strips scripts, HTML injection, foreignObject, event handlers, and dangerous URLs from rendered SVG', async () => {
    const maliciousSvg = `
      <svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" onload="alert('svg-xss')">
        <script>alert('script-xss')</script>
        <foreignObject width="100" height="50">
          <body xmlns="http://www.w3.org/1999/xhtml">
            <img src="x" onerror="alert('html-xss')" />
            <iframe src="https://evil.example/frame"></iframe>
          </body>
        </foreignObject>
        <style>@import url('https://evil.example/a.css'); .node { fill: #fff; background: url("https://evil.example/bg.png"); }</style>
        <g onclick="alert('g-click')" onmouseover="alert('hover')">
          <a href="javascript:alert('link-xss')" xlink:href="javascript:alert('xlink-xss')">
            <rect width="50" height="20" style="background: url(https://evil.example/track.png)" />
            <text x="10" y="15">Safe Label</text>
          </a>
          <a href="https://evil.example/phish">
            <text x="10" y="35">Callback Node</text>
          </a>
          <use href="#arrow" />
          <use xlink:href="data:text/html,<script>alert(1)</script>" />
        </g>
      </svg>
    `;

    const clean = sanitizeMermaidSvg(maliciousSvg);
    expect(clean).not.toMatch(/<script/i);
    expect(clean).not.toMatch(/<foreignObject/i);
    expect(clean).not.toMatch(/<img/i);
    expect(clean).not.toMatch(/<iframe/i);
    expect(clean).not.toMatch(/onload=/i);
    expect(clean).not.toMatch(/onclick=/i);
    expect(clean).not.toMatch(/onmouseover=/i);
    expect(clean).not.toMatch(/onerror=/i);
    expect(clean).not.toMatch(/javascript:/i);
    expect(clean).not.toMatch(/data:text\/html/i);
    expect(clean).not.toMatch(/https:\/\/evil\.example/i);
    expect(clean).not.toMatch(/@import/i);
    expect(clean).toContain('Safe Label');
    expect(clean).toContain('Callback Node');
    expect(clean).toContain('href="#arrow"');

    // Verify DiagramRenderer mounts the sanitized DOM without unsafe attributes/elements
    vi.mocked(mermaid.render).mockResolvedValueOnce({
      svg: maliciousSvg,
      diagramType: 'flowchart',
    });

    render(<DiagramRenderer syntax="MERMAID" content={'graph TD\n  A["<img src=x onerror=alert(1)>"]\n  click A "javascript:alert(1)"'} />);

    await waitFor(() => {
      const container = screen.getByTestId('mermaid-diagram-container');
      const svg = container.querySelector('svg');
      expect(svg).toBeInTheDocument();
      expect(svg?.getAttribute('onload')).toBeNull();
      expect(container.querySelector('script')).toBeNull();
      expect(container.querySelector('foreignObject')).toBeNull();
      expect(container.querySelector('img')).toBeNull();
      expect(container.querySelector('a')).toBeNull();
      expect(container.innerHTML).not.toMatch(/javascript:|onclick|onload|onerror|evil\.example/i);
      expect(container.textContent).toContain('Safe Label');
    });
  });
});
