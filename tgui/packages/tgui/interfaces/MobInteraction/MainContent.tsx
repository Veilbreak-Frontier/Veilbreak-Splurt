import { useState } from 'react';
// VEILBREAK EDIT ADDITION BEGIN - Interaction subtle ping toggle
import { useBackend } from '../../backend';
// VEILBREAK EDIT ADDITION END
import {
  Button,
  Icon,
  Input,
  Section,
  Stack,
  Tabs,
} from 'tgui-core/components';

import {
  CharacterPrefsTab,
  ContentPreferencesTab,
  GenitalTab,
  InteractionsTab,
  LewdItemsTab,
} from './tabs';

export const MainContent = () => {
  // VEILBREAK EDIT ADDITION BEGIN - Interaction subtle ping toggle
  const { act, data } = useBackend<{ interaction_subtle_sound?: boolean }>();
  const pingEnabled = !!data.interaction_subtle_sound;
  // VEILBREAK EDIT ADDITION END
  const [searchText, setSearchText] = useState('');
  const [tabIndex, setTabIndex] = useState(0);
  const [inFavorites, setInFavorites] = useState(false);
  const [showCategories, setShowCategories] = useState(false);

  return (
    <Section fill>
      <Stack vertical fill>
        <Stack.Item>
          <Tabs fluid textAlign="center">
            <Tabs.Tab
              selected={tabIndex === 0}
              onClick={() => setTabIndex(0)}
              rightSlot={
                <Button
                  icon={inFavorites ? 'star' : 'star-o'}
                  color="transparent"
                  onClick={() => setInFavorites(!inFavorites)}
                  tooltip={`Click here to ${inFavorites ? 'show all' : 'show favorites'}`}
                />
              }
            >
              Interactions
            </Tabs.Tab>
            <Tabs.Tab selected={tabIndex === 1} onClick={() => setTabIndex(1)}>
              Genital Options
            </Tabs.Tab>
            <Tabs.Tab selected={tabIndex === 2} onClick={() => setTabIndex(2)}>
              Character Prefs
            </Tabs.Tab>
            <Tabs.Tab selected={tabIndex === 3} onClick={() => setTabIndex(3)}>
              Content Prefs
            </Tabs.Tab>
            <Tabs.Tab selected={tabIndex === 4} onClick={() => setTabIndex(4)}>
              Lewd Items
            </Tabs.Tab>
          </Tabs>
        </Stack.Item>
        <Stack.Item>
          <Stack align="baseline" fill>
            <Stack.Item>
              <Icon name="search" />
            </Stack.Item>
            <Stack.Item grow>
              <Input
                fluid
                placeholder={
                  tabIndex === 0
                    ? 'Search for an interaction'
                    : tabIndex === 1
                      ? 'Search for a genital'
                      : tabIndex === 3
                        ? 'Search for a content preference'
                        : tabIndex === 4
                          ? 'Search for an item'
                          : 'Searching is unavailable for this tab'
                }
                onChange={(value) => setSearchText(value)}
              />
            </Stack.Item>
            {tabIndex === 0 && (
              <>
                {/* VEILBREAK EDIT ADDITION BEGIN - Interaction subtle ping toggle */}
                <Stack.Item>
                  <Button
                    icon={pingEnabled ? 'volume-up' : 'volume-off'}
                    color={pingEnabled ? 'green' : 'red'}
                    tooltip={
                      pingEnabled
                        ? 'Mute Interaction Ping'
                        : 'Unmute Interaction Ping'
                    }
                    onClick={() =>
                      act('pref', { pref: 'interaction_subtle_sound' })
                    }
                  />
                </Stack.Item>
                {/* VEILBREAK EDIT ADDITION END */}
                <Stack.Item>
                  <Button
                    icon={showCategories ? 'folder' : 'list'}
                    color="green"
                    tooltip={
                      showCategories ? 'Hide Categories' : 'Show Categories'
                    }
                    onClick={() => setShowCategories(!showCategories)}
                  />
                </Stack.Item>
              </>
            )}
          </Stack>
        </Stack.Item>
        <Stack.Item grow basis={0} mb={-2.3}>
          <Section scrollable fill>
            {(() => {
              switch (tabIndex) {
                case 1:
                  return <GenitalTab searchText={searchText} />;
                case 2:
                  return <CharacterPrefsTab />;
                case 3:
                  return <ContentPreferencesTab searchText={searchText} />;
                case 4:
                  return <LewdItemsTab searchText={searchText} />;
                default:
                  return (
                    <InteractionsTab
                      searchText={searchText}
                      inFavorites={inFavorites}
                      showCategories={showCategories}
                    />
                  );
              }
            })()}
          </Section>
        </Stack.Item>
      </Stack>
    </Section>
  );
};
