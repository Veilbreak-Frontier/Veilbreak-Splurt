// THIS IS A SKYRAT UI FILE
import { useBackend } from 'tgui/backend';
import { Button, Stack } from 'tgui-core/components';

import type {
  FeatureChoiced,
  FeatureChoicedServerData,
  FeatureValueProps,
} from '../../base';
import { FeatureDropdownInput } from '../../dropdowns';

function FeatureLaughDropdownInput(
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
            act('play_laugh');
          }}
          icon="play"
          tooltip="Test laugh"
          width="100%"
          height="100%"
          disabled={!serverData?.choices?.length || value === 'No Laugh'}
        />
      </Stack.Item>
    </Stack>
  );
}

export const character_laugh: FeatureChoiced = {
  name: 'Character Laugh',
  component: FeatureLaughDropdownInput,
};
