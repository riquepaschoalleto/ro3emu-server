using System;
using TMPro;
using UnityEngine;
using UnityEngine.UI;

namespace Ro3Emu.ClientHooks
{
    /// <summary>
    /// Appends a client-only section to the live graphics settings scroll, without replacing native rows or
    /// changing signed Lua/assets. The actual view is discovered by its settings ancestry and graphics labels.
    /// An unrecognized or incompatible layout is left alone. All actions share GraphicsEnhancer's state.
    /// </summary>
    internal static class GraphicsSettingsMenu
    {
        private const string SectionName = "Ro3Emu_GraphicsSettings";
        private static readonly string[] PresetNames = { "Desativado", "Leve (padrão móvel)", "Aprimorado", "Cinematográfico" };
        // Match the parchment, brown ink and olive selection of the native graphics screen.
        private static readonly Color ButtonColor = new Color32(224, 210, 179, 255);
        private static readonly Color HoverColor = new Color32(245, 232, 199, 255);
        private static readonly Color PressedColor = new Color32(197, 179, 142, 255);
        private static readonly Color SelectedColor = new Color32(215, 219, 190, 255);
        private static readonly Color BorderColor = new Color32(151, 129, 94, 255);
        private static readonly Color SelectedBorder = new Color32(100, 120, 75, 255);
        private static readonly Color TextColor = new Color32(91, 72, 49, 255);
        private static readonly Color DisabledColor = new Color32(185, 173, 150, 255);
        private static readonly Color DisabledText = new Color32(117, 105, 86, 255);
        private static readonly Button[] Presets = new Button[4];
        private static Sprite _solidSprite, _circleSprite;

        private static float _nextScan;
        private static ScrollRect _scroll;
        private static Transform _owner;
        private static RectTransform _section, _manualContent;
        private static float _originalHeight, _extendedHeight;
        private static TMP_Text _status, _hudLabel, _testLabel;
        private static readonly Image[] PresetDots = new Image[4];
        private static Image _hudDot;
        private static Button _hud, _test, _report;
        private static bool _queued;
        private static Transform _benchmarkOwner;
        private static float _startAfter = -1f;
        private static int _lastDiagnostic;
        private static int _lastCandidate;

        internal static void Tick()
        {
            if (Time.unscaledTime < _nextScan) return;
            _nextScan = Time.unscaledTime + 0.75f;
            try
            {
                TickQueuedBenchmark();
                if (_section != null && _scroll != null && _scroll.isActiveAndEnabled
                    && _scroll.content == _section.parent && _owner != null && _owner.gameObject.activeInHierarchy
                    && GraphicsLabels(_scroll.content, out _) >= 2)
                {
                    Refresh();
                    return;
                }

                Detach();
                foreach (var scroll in UnityEngine.Object.FindObjectsOfType<ScrollRect>())
                {
                    if (scroll == null || !scroll.isActiveAndEnabled || !scroll.vertical || scroll.content == null) continue;
                    var owner = SettingsOwner(scroll.transform);
                    if (owner == null) continue;
                    int evidence = GraphicsLabels(scroll.content, out var sample);
                    if (_lastCandidate != owner.GetInstanceID())
                    {
                        _lastCandidate = owner.GetInstanceID();
                        Debug.Log("[Ro3Emu.GraphicsMenu] Settings scroll candidate: " + PathOf(scroll.content) + "; graphics categories=" + evidence);
                    }
                    if (evidence < 2 || sample == null || sample.font == null) continue;
                    if (Attach(scroll, owner, sample))
                    {
                        _lastDiagnostic = 0;
                        Refresh();
                        return;
                    }
                    if (_lastDiagnostic != owner.GetInstanceID())
                    {
                        _lastDiagnostic = owner.GetInstanceID();
                        Debug.LogWarning("[Ro3Emu.GraphicsMenu] Graphics scroll recognized but layout unsupported: " + PathOf(scroll.content));
                    }
                }
                // The settings screen is not normally open: avoid repeated global UI scans during gameplay.
                _nextScan = Time.unscaledTime + 1.5f;
            }
            catch (Exception e)
            {
                Debug.LogWarning("[Ro3Emu.GraphicsMenu] " + e);
                Detach();
                _nextScan = Time.unscaledTime + 5f;
            }
        }

        private static Transform SettingsOwner(Transform start)
        {
            Transform result = null;
            for (var t = start; t != null; t = t.parent)
            {
                string name = t.name;
                if (!name.StartsWith("UI_Sys_", StringComparison.OrdinalIgnoreCase) &&
                    !name.StartsWith("UI_Com_", StringComparison.OrdinalIgnoreCase)) continue;
                if (name.StartsWith("UI_Sys_Set", StringComparison.OrdinalIgnoreCase) ||
                    name.StartsWith("UI_Com_Set", StringComparison.OrdinalIgnoreCase) ||
                    Has(name, "setting", "option", "systemset", "graphicsconfig"))
                    result = t;
            }
            return result;
        }

        private static bool Has(string value, params string[] words)
        {
            foreach (string word in words)
                if (value.Contains(word, StringComparison.OrdinalIgnoreCase)) return true;
            return false;
        }

        private static int GraphicsLabels(RectTransform content, out TMP_Text sample)
        {
            sample = null;
            int mask = 0;
            foreach (var label in content.GetComponentsInChildren<TMP_Text>(false))
            {
                if (label == null || !label.isActiveAndEnabled || string.IsNullOrEmpty(label.text)) continue;
                if (_section != null && label.transform.IsChildOf(_section)) continue;
                string s = label.text.Trim();
                int flag = 0;
                if (Has(s, "graphics quality", "image quality", "graphic quality", "qualidade gráfica", "qualidade grafica", "display quality", "畫質", "画质", "畫面品質", "画面质量")) flag = 1;
                else if (Has(s, "resolution", "resolução", "resolucao", "解析度", "分辨率", "解像度")) flag = 2;
                else if (Has(s, "frame rate", "framerate", "fps", "taxa de quadros", "幀率", "帧率", "フレームレート")) flag = 4;
                else if (Has(s, "shadow", "sombra", "陰影", "阴影", "影品質")) flag = 8;
                else if (Has(s, "anti-alias", "antialias", "texture quality", "textura", "抗鋸齒", "抗锯齿", "材質品質")) flag = 16;
                else if (Has(s, "render scale", "render quality", "renderização", "renderizacao", "渲染", "レンダリング")) flag = 32;
                else if (Has(s, "character display", "display distance", "view distance", "distância de visão", "顯示距離", "显示距离")) flag = 64;
                if (flag == 0) continue;
                mask |= flag;
                if (sample == null && label.font != null) sample = label;
            }

            int count = 0;
            for (int i = mask; i != 0; i >>= 1) count += i & 1;
            return count;
        }

        private static string PathOf(Transform t)
        {
            string path = t.name;
            for (var p = t.parent; p != null; p = p.parent) path = p.name + "/" + path;
            return path;
        }

        private static bool Attach(ScrollRect scroll, Transform owner, TMP_Text sample)
        {
            var content = scroll.content;
            if (content.Find(SectionName) != null) return false;
            var group = content.GetComponent<LayoutGroup>();
            var vertical = group as VerticalLayoutGroup;
            var fitter = content.GetComponent<ContentSizeFitter>();
            if (group != null && vertical == null) return false;
            if (vertical != null && !vertical.isActiveAndEnabled) return false;
            bool fitted = vertical != null && fitter != null && fitter.isActiveAndEnabled &&
                fitter.verticalFit != ContentSizeFitter.FitMode.Unconstrained;
            bool manual = !fitted;

            // Only extend a manually sized, top-pivoted content. Never resize a stretch/fixed-grid view.
            if (manual && (content.pivot.y < 0.95f || Mathf.Abs(content.anchorMax.y - content.anchorMin.y) > 0.001f ||
                (fitter != null && fitter.isActiveAndEnabled && fitter.verticalFit != ContentSizeFitter.FitMode.Unconstrained)))
                return false;
            if (manual && vertical != null && vertical.childAlignment != TextAnchor.UpperLeft &&
                vertical.childAlignment != TextAnchor.UpperCenter && vertical.childAlignment != TextAnchor.UpperRight)
                return false;

            float width = content.rect.width - (vertical != null ? vertical.padding.horizontal : 0);
            float font = Mathf.Clamp(sample.fontSize, 16f, 32f);
            if (width < font * 10f || content.rect.height < 1f) return false;
            bool wide = width >= font * 42f;
            float height = font * (wide ? 8.8f : 13f);
            var section = NewRect(SectionName, content);
            _section = section;
            _owner = owner;
            _scroll = scroll;
            section.gameObject.SetActive(false);
            section.SetAsLastSibling();
            if (vertical != null)
            {
                section.sizeDelta = new Vector2(width, height);
                var item = section.gameObject.AddComponent<LayoutElement>();
                item.minHeight = height;
                item.preferredHeight = height;
                item.flexibleHeight = 0;
                item.minWidth = 0;
                item.preferredWidth = width;
            }
            else
            {
                section.anchorMin = new Vector2(0f, 1f);
                section.anchorMax = new Vector2(1f, 1f);
                section.pivot = new Vector2(0.5f, 1f);
                section.sizeDelta = new Vector2(-12f, height);
                section.anchoredPosition = new Vector2(0f, -content.rect.height - 8f);
            }

            if (manual)
            {
                _manualContent = content;
                _originalHeight = content.rect.height;
                _extendedHeight = _originalHeight + height + (vertical != null ? Mathf.Max(0f, vertical.spacing) : 16f);
                content.SetSizeWithCurrentAnchors(RectTransform.Axis.Vertical, _extendedHeight);
            }

            BuildControls(section, content, sample, font, wide);

            section.gameObject.SetActive(true);
            LayoutRebuilder.ForceRebuildLayoutImmediate(content);
            Debug.Log("[Ro3Emu.GraphicsMenu] Attached: " + PathOf(content));
            return true;
        }

        private static void BuildControls(RectTransform section, RectTransform content, TMP_Text sample, float font, bool wide)
        {
            // Reuse the native section heading font when it is present, otherwise the graphics label font.
            TMP_Text heading = sample;
            foreach (var text in content.GetComponentsInChildren<TMP_Text>(false))
            {
                if (text.font != null && Has(text.text ?? "", "Qualidade Visual", "Visual Quality", "Graphics Quality"))
                {
                    heading = text;
                    break;
                }
            }

            var title = Label(section, heading.font, "Aprimoramento gráfico", font * 1.06f, 0.025f, 0.84f, 0.58f, 0.99f);
            title.alignment = TextAlignmentOptions.MidlineLeft;
            title.fontStyle = heading.fontStyle;
            _status = Label(section, sample.font, "", font * 0.80f, 0.58f, 0.84f, 0.975f, 0.99f);
            _status.alignment = TextAlignmentOptions.MidlineRight;

            var divider = NewRect("Divider", section);
            Anchor(divider, 0.02f, 0.815f, 0.98f, 0.815f);
            divider.sizeDelta = new Vector2(0f, Mathf.Max(1f, font * 0.075f));
            var line = AddImage(divider, SolidSprite(), BorderColor, false);
            line.color = new Color(BorderColor.r, BorderColor.g, BorderColor.b, 0.65f);

            BuildPresetButtons(section, sample.font, font, wide);
            BuildActionButtons(section, sample.font, font, wide);
            var note = Label(section, sample.font, "Desativar restaura as opções originais após reiniciar o jogo.",
                font * 0.76f, 0.025f, 0.015f, 0.975f, wide ? 0.20f : 0.13f);
            note.alignment = TextAlignmentOptions.MidlineLeft;
        }

        private static void BuildPresetButtons(RectTransform section, TMP_FontAsset fontAsset, float font, bool wide)
        {
            for (int i = 0; i < Presets.Length; i++)
            {
                int mode = i - 1;
                float left = wide ? 0.025f + i * 0.24f : 0.025f + i % 2 * 0.48f;
                float top = wide ? 0.76f : i < 2 ? 0.78f : 0.62f;
                float height = wide ? 0.22f : 0.14f;
                Presets[i] = MakeButton(section, fontAsset, PresetNames[i], font * 0.91f,
                    left, top - height, left + (wide ? 0.23f : 0.465f), top, () => SelectPreset(mode), out var label);
                PresetDots[i] = AddRadio(Presets[i], label, font);
            }
        }

        private static void BuildActionButtons(RectTransform section, TMP_FontAsset fontAsset, float font, bool wide)
        {
            _hud = MakeButton(section, fontAsset, "", font * 0.87f, 0.025f, wide ? 0.29f : 0.30f,
                wide ? 0.415f : 0.975f, wide ? 0.49f : 0.44f, GraphicsEnhancer.ToggleHud, out _hudLabel);
            _hudDot = AddRadio(_hud, _hudLabel, font);
            _test = MakeButton(section, fontAsset, "", font * 0.87f, wide ? 0.425f : 0.025f,
                wide ? 0.29f : 0.14f, wide ? 0.695f : 0.49f, wide ? 0.49f : 0.28f, QueueBenchmark, out _testLabel);
            _report = MakeButton(section, fontAsset, "Ver relatório", font * 0.87f, wide ? 0.705f : 0.505f,
                wide ? 0.29f : 0.14f, 0.975f, wide ? 0.49f : 0.28f, GraphicsEnhancer.ShowBenchmarkReport, out _);
        }

        private static Sprite SolidSprite()
        {
            if (_solidSprite == null)
            {
                var texture = Texture2D.whiteTexture;
                _solidSprite = Sprite.Create(texture, new Rect(0, 0, texture.width, texture.height), new Vector2(0.5f, 0.5f));
                _solidSprite.hideFlags = HideFlags.DontUnloadUnusedAsset;
            }
            return _solidSprite;
        }

        private static Sprite CircleSprite()
        {
            if (_circleSprite != null) return _circleSprite;
            const int Size = 32;
            var pixels = new Color32[Size * Size];
            for (int y = 0; y < Size; y++)
                for (int x = 0; x < Size; x++)
                {
                    float dx = x + 0.5f - Size * 0.5f;
                    float dy = y + 0.5f - Size * 0.5f;
                    byte alpha = (byte)(Mathf.Clamp01(Size * 0.5f - Mathf.Sqrt(dx * dx + dy * dy)) * 255f);
                    pixels[y * Size + x] = new Color32(255, 255, 255, alpha);
                }
            var texture = new Texture2D(Size, Size, TextureFormat.RGBA32, false)
            { filterMode = FilterMode.Bilinear, hideFlags = HideFlags.DontUnloadUnusedAsset };
            texture.SetPixels32(pixels);
            texture.Apply();
            _circleSprite = Sprite.Create(texture, new Rect(0, 0, Size, Size), new Vector2(0.5f, 0.5f));
            _circleSprite.hideFlags = HideFlags.DontUnloadUnusedAsset;
            return _circleSprite;
        }

        private static Image AddImage(RectTransform rect, Sprite sprite, Color color, bool raycast)
        {
            var image = rect.gameObject.AddComponent<Image>();
            image.sprite = sprite;
            image.color = color;
            image.raycastTarget = raycast;
            return image;
        }

        private static Image AddRadio(Button button, TMP_Text label, float font)
        {
            var marker = NewRect("RadioBorder", button.transform);
            marker.anchorMin = marker.anchorMax = new Vector2(0f, 0.5f);
            marker.sizeDelta = Vector2.one * (font * 1.05f);
            marker.anchoredPosition = new Vector2(font * 0.92f, 0f);
            AddImage(marker, CircleSprite(), BorderColor, false);

            var inner = NewRect("RadioInner", marker);
            Anchor(inner, 0.13f, 0.13f, 0.87f, 0.87f);
            AddImage(inner, CircleSprite(), new Color32(247, 237, 211, 255), false);

            var dot = NewRect("RadioSelected", inner);
            Anchor(dot, 0.19f, 0.19f, 0.81f, 0.81f);
            var selected = AddImage(dot, CircleSprite(), SelectedBorder, false);
            selected.enabled = false;

            var labelRect = label.rectTransform;
            labelRect.anchorMin = Vector2.zero;
            labelRect.anchorMax = Vector2.one;
            labelRect.offsetMin = new Vector2(font * 1.8f, 1f);
            labelRect.offsetMax = new Vector2(-font * 0.35f, -1f);
            label.alignment = TextAlignmentOptions.MidlineLeft;
            return selected;
        }

        private static RectTransform NewRect(string name, Transform parent)
        {
            var go = new GameObject(name, typeof(RectTransform));
            go.layer = parent.gameObject.layer;
            var rect = (RectTransform)go.transform;
            rect.SetParent(parent, false);
            return rect;
        }

        private static void Anchor(RectTransform rect, float left, float bottom, float right, float top)
        {
            rect.anchorMin = new Vector2(left, bottom);
            rect.anchorMax = new Vector2(right, top);
            rect.offsetMin = rect.offsetMax = Vector2.zero;
        }

        private static TMP_Text Label(Transform parent, TMP_FontAsset font, string text, float size,
            float left, float bottom, float right, float top)
        {
            var rect = NewRect("Text", parent);
            Anchor(rect, left, bottom, right, top);
            var label = rect.gameObject.AddComponent<TextMeshProUGUI>();
            label.font = font;
            label.text = text;
            label.fontSize = size;
            label.color = TextColor;
            label.alignment = TextAlignmentOptions.Center;
            label.enableAutoSizing = true;
            label.fontSizeMin = size * 0.66f;
            label.fontSizeMax = size;
            label.raycastTarget = false;
            return label;
        }

        private static Button MakeButton(Transform parent, TMP_FontAsset font, string text, float size,
            float left, float bottom, float right, float top, Action action, out TMP_Text label)
        {
            var rect = NewRect("Button", parent);
            Anchor(rect, left, bottom, right, top);
            // The border remains visible even when the selectable tint is disabled.
            // Explicit sprites keep both layers drawable on the client's CanvasRenderer.
            AddImage(rect, SolidSprite(), BorderColor, true);
            var fillRect = NewRect("Fill", rect);
            Anchor(fillRect, 0f, 0f, 1f, 1f);
            float inset = Mathf.Max(1f, size * 0.085f);
            fillRect.offsetMin = new Vector2(inset, inset);
            fillRect.offsetMax = new Vector2(-inset, -inset);
            var fill = AddImage(fillRect, SolidSprite(), Color.white, false);
            var button = rect.gameObject.AddComponent<Button>();
            button.targetGraphic = fill;
            button.transition = Selectable.Transition.ColorTint;
            Tint(button, false);
            button.onClick.AddListener(() => Execute(action));
            label = Label(rect, font, text, size, 0.025f, 0.03f, 0.975f, 0.97f);
            return button;
        }

        private static void Tint(Button button, bool selected)
        {
            Color normal = selected ? SelectedColor : ButtonColor;
            var colors = button.colors;
            colors.normalColor = normal;
            colors.highlightedColor = HoverColor;
            colors.pressedColor = PressedColor;
            colors.selectedColor = normal;
            colors.disabledColor = DisabledColor;
            colors.colorMultiplier = 1f;
            if (!button.colors.Equals(colors)) button.colors = colors;
            var border = button.GetComponent<Image>();
            if (border != null) border.color = selected ? SelectedBorder : BorderColor;
            var label = button.GetComponentInChildren<TMP_Text>(true);
            if (label != null) label.color = button.interactable ? TextColor : DisabledText;
        }

        private static void Execute(Action action)
        {
            try
            {
                action();
                if (_section != null) Refresh();
            }
            catch (Exception e) { Debug.LogWarning("[Ro3Emu.GraphicsMenu] Action failed: " + e); }
        }

        private static void SelectPreset(int mode)
        {
            if (GraphicsEnhancer.IsBenchmarking) return;
            CancelQueued();
            if (mode < 0) GraphicsEnhancer.TurnOff();
            else if (!GraphicsEnhancer.IsEnabled || GraphicsEnhancer.CurrentPreset != (GraphicsEnhancer.Preset)mode)
                GraphicsEnhancer.SetPreset((GraphicsEnhancer.Preset)mode);
        }

        private static void QueueBenchmark()
        {
            if (_queued) { CancelQueued(); return; }
            if (!GraphicsEnhancer.IsEnabled || GraphicsEnhancer.IsBenchmarking || _owner == null) return;
            _queued = true;
            _benchmarkOwner = _owner;
            _startAfter = -1f;
        }

        private static void CancelQueued()
        {
            _queued = false;
            _benchmarkOwner = null;
            _startAfter = -1f;
        }

        private static void TickQueuedBenchmark()
        {
            if (!_queued) return;
            if (!GraphicsEnhancer.IsEnabled || GraphicsEnhancer.IsBenchmarking) { CancelQueued(); return; }
            if (_benchmarkOwner != null && _benchmarkOwner.gameObject.activeInHierarchy)
            {
                _startAfter = -1f;
                return;
            }
            if (_startAfter < 0f) { _startAfter = Time.unscaledTime + 1f; return; }
            if (Time.unscaledTime < _startAfter) return;
            CancelQueued();
            GraphicsEnhancer.StartBenchmark();
        }

        private static void Refresh()
        {
            bool enabled = GraphicsEnhancer.IsEnabled;
            bool busy = GraphicsEnhancer.IsBenchmarking;
            int selected = enabled ? (int)GraphicsEnhancer.CurrentPreset + 1 : 0;
            _status.text = busy ? "Teste de desempenho em andamento..." :
                _queued ? "Feche as configurações para iniciar o teste." : "Modo atual: " + PresetNames[selected];
            for (int i = 0; i < Presets.Length; i++)
            {
                Presets[i].interactable = !busy;
                Tint(Presets[i], selected == i);
                PresetDots[i].enabled = selected == i;
            }
            _hud.interactable = enabled && !busy;
            bool hudOn = enabled && GraphicsEnhancer.IsHudVisible;
            _hudLabel.text = "Monitor de FPS: " + (hudOn ? "Ativado" : "Desativado");
            _hudDot.enabled = hudOn;
            Tint(_hud, hudOn);
            _test.interactable = enabled && !busy;
            _testLabel.text = _queued ? "Cancelar teste" : "Testar desempenho";
            _report.interactable = GraphicsEnhancer.HasBenchmarkReport && !busy;
            Tint(_test, _queued);
            Tint(_report, false);
        }

        private static void Detach()
        {
            var section = _section;
            var content = section != null ? section.parent as RectTransform : null;
            if (section != null)
            {
                section.gameObject.SetActive(false);
                UnityEngine.Object.Destroy(section.gameObject);
            }
            // Restore only a height we still own. Never overwrite a native resize that happened in the meantime.
            if (_manualContent != null && Mathf.Abs(_manualContent.rect.height - _extendedHeight) < 0.5f)
                _manualContent.SetSizeWithCurrentAnchors(RectTransform.Axis.Vertical, _originalHeight);
            if (content != null) LayoutRebuilder.ForceRebuildLayoutImmediate(content);
            _section = _manualContent = null;
            _scroll = null;
            _owner = null;
        }
    }
}
