// THIS IS A SKYRAT UI FILE
import { useBackend } from 'tgui/backend';
import { Button, Stack } from 'tgui-core/components';

import type {
  FeatureChoiced,
  FeatureChoicedServerData,
  FeatureValueProps,
} from '../../base';
import { FeatureDropdownInput } from '../../dropdowns';

function FeatureScreamDropdownInput(
  props: FeatureValueProps<string, string, FeatureChoicedServerData>,
) {
  const { act } = useBackend();
  const { serverData, value } = props;

  return (
    <Stack>
      <Stack.Item grow>
        <FeatureDropdownInput {...props} />
      </Stack.Item>
      <Stack.Item>
        <Button
          onClick={() => {
            act('play_scream');
          }}
          icon="play"
          tooltip="Test scream"
          width="100%"
          height="100%"
          disabled={!serverData?.choices?.length || value === 'No Scream'}
        />
      </Stack.Item>
    </Stack>
  );
}

export const character_scream: FeatureChoiced = {
  name: 'Character Scream',
  component: FeatureScreamDropdownInput,
};
