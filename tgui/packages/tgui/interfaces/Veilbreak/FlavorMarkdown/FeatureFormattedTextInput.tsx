import { useEffect, useState } from 'react';
import { Box, Button, Section, Stack, TextArea } from 'tgui-core/components';
import type { FeatureValueProps } from '../../PreferencesMenu/preferences/features/base';
import { renderFlavorMarkdown } from './flavorMarkdown';

export const FORMATTED_TEXT_FEATURE_IDS = new Set([
  'flavor_text',
  'silicon_flavor_text',
  'flavor_text_nsfw',
  'silicon_flavor_text_nsfw',
  'ooc_notes',
  'ooc_notes_silicon',
  'character_ad',
]);

type FormattedTextData = {
  maximum_length: number;
};

export const FeatureFormattedTextInput = (
  props: FeatureValueProps<string, string, FormattedTextData>,
) => {
  const [draft, setDraft] = useState(() =>
    typeof props.value === 'string' ? props.value : '',
  );
  const [showHelp, setShowHelp] = useState(false);
  const [showPreview, setShowPreview] = useState(false);

  useEffect(() => {
    setDraft(typeof props.value === 'string' ? props.value : '');
  }, [props.value]);

  const safeDraft = typeof draft === 'string' ? draft : '';
  const maxLen = props.serverData?.maximum_length;

  if (!props.serverData) {
    return <Box>Loading...</Box>;
  }

  return (
    <Stack vertical>
      <Stack.Item>
        <Stack justify="space-between" align="center">
          <Stack.Item>
            <Button
              icon="eye"
              selected={showPreview}
              onClick={() => setShowPreview(!showPreview)}
            >
              {showPreview ? 'Edit Text' : 'Preview'}
            </Button>
            <Button
              icon="question-circle"
              selected={showHelp}
              onClick={() => setShowHelp(!showHelp)}
            >
              Formatting Help
            </Button>
          </Stack.Item>
          <Stack.Item color="label" fontSize="0.9em">
            {safeDraft.length}{maxLen ? ` / ${maxLen}` : ''}
          </Stack.Item>
        </Stack>
      </Stack.Item>

      {showHelp && (
        <Stack.Item>
          <Section fitted p={1} backgroundColor="rgba(0, 0, 0, 0.35)">
            <Box fontSize="0.95em" lineHeight={1.5}>
              You can use backslash (\) to escape special characters.
              <br />
              <code># text</code> : Defines a header (<code>#</code> to{' '}
              <code>####</code>).
              <br />
              <code>|text|</code> : Centers the text.
              <br />
              <code>**text**</code> : Makes the text <b>bold</b>.
              <br />
              <code>*text*</code> : Makes the text <i>italic</i>.
              <br />
              <code>^text^</code> : Increases the{' '}
              <span style={{ fontSize: '1.2em' }}>size</span> of the text.
              <br />
              <code>((text))</code> : Decreases the{' '}
              <span style={{ fontSize: '0.82em' }}>size</span> of the text.
              <br />
              <code>* item</code> : An unordered list item.
              <br />
              <code>---</code> : Adds a horizontal rule.
              <br />
              <code>-=FFFFFFtext=-</code> : Adds a specific{' '}
              <span style={{ color: '#4fc3f7' }}>colour</span> (6-digit hex) to
              text.
            </Box>
          </Section>
        </Stack.Item>
      )}

      <Stack.Item>
        {showPreview ? (
          <Section
            minHeight="156px"
            maxHeight="420px"
            style={{ overflowY: 'auto' }}
            fontSize="14px"
            lineHeight="1.6"
            preserveWhitespace
          >
            {safeDraft ? (
              renderFlavorMarkdown(safeDraft)
            ) : (
              <Box color="label" italic>
                Nothing to preview.
              </Box>
            )}
          </Section>
        ) : (
          <TextArea
            height="156px"
            fluid
            value={safeDraft}
            maxLength={maxLen}
            onInput={(_, val) => setDraft(val)}
            onBlur={(val) => {
              setDraft(val);
              props.handleSetValue(val);
            }}
          />
        )}
      </Stack.Item>
    </Stack>
  );
};
