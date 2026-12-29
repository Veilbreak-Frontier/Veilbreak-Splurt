// THIS IS A SKYRAT UI FILE
import { useState } from 'react';
import {
  Box,
  Button,
  ByondUi,
  Section,
  Stack,
  Tabs,
} from 'tgui-core/components';

import { resolveAsset } from '../assets';
import { useBackend } from '../backend';
import { Window } from '../layouts';
// VEILBREAK EDIT START - Flavor text markdown renderer
import { renderFlavorMarkdown } from './Veilbreak/FlavorMarkdown/flavorMarkdown';
// VEILBREAK EDIT END

const formatURLs = (text) => {
  if (!text) return;
  const parts = [];
  const regex = /https?:\/\/[^\s/$.?#].[^\s]*/gi;
  let lastIndex = 0;

  text.replace(regex, (url, index) => {
    parts.push(text.substring(lastIndex, index));
    parts.push(
      <a
        style={{
          color: '#0591e3',
          'text-decoration': 'none',
        }}
        href={url}
      >
        {url}
      </a>,
    );
    lastIndex = index + url.length;
    return url;
  });

  parts.push(text.substring(lastIndex));

  return <div>{parts}</div>;
};

export const ExaminePanel = () => {
  const [tabIndex, setTabIndex] = useState(1);
  const [lowerTabIndex, setLowerTabIndex] = useState(1);
  const [page, setPage] = useState('main');
  {/* VEILBREAK EDIT START - NSFW Art Reference tab state */}
  const [artRefTab, setArtRefTab] = useState('sfw');
  {/* VEILBREAK EDIT END */}
  const { act, data } = useBackend();

  const {
    character_name,
    obscured,
    assigned_map,
    flavor_text,
    flavor_text_nsfw,
    ooc_notes,
    custom_species,
    custom_species_lore,
    character_ad,
    headshot,
    headshot_nsfw,
    art_ref,
    art_ref_nsfw,
    art_ref_nsfw_url,
  } = data;

  const handlePageChange = (page, newPage) => {
    setPage(newPage);
  };

  //This does not fix the problem, however, it does make it work right now. I am so sorry.
  const [previewKey, setPreviewKey] = useState(0);
  if (previewKey === 0 && assigned_map) {
    setTimeout(() => {
      setPreviewKey(1);
    }, 200);
  }

  return (
    <Window
      title={`${character_name}'s Examine Panel`}
      width={900}
      height={670}
    >
      <Window.Content>
        {page === 'main' ? (
          <>
            {/* VEILBREAK EDIT START - Support SFW + NSFW Art Reference URLs */}
            {(art_ref || art_ref_nsfw_url) && (
              <Button
                color={
                  data.art_ref_nsfw || (!art_ref && art_ref_nsfw_url)
                    ? 'pink'
                    : 'green'
                }
                tooltip={
                  data.art_ref_nsfw || (!art_ref && art_ref_nsfw_url)
                    ? 'NSFW Reference Image'
                    : art_ref_nsfw_url
                      ? 'Reference Images (SFW & NSFW)'
                      : 'Reference Image'
                }
                icon="image"
                style={{
                  position: 'absolute',
                  bottom: '10px',
                  right: '10px',
                  zIndex: 1,
                }}
                onClick={() => {
                  setArtRefTab(
                    !art_ref && art_ref_nsfw_url ? 'nsfw' : 'sfw'
                  );
                  handlePageChange(setPage, 'image');
                }}
              />
            )}
            {/* VEILBREAK EDIT END */}
            <Stack>
              <Stack.Item style={{ width: '30%' }}>
                {!headshot ? (
                  <Section
                    fill
                    style={{ textAlign: 'center' }}
                    title="Character Preview"
                  >
                    <ByondUi
                      key={previewKey}
                      height="100%"
                      width="100%"
                      className="ExaminePanel__map"
                      params={{
                        id: assigned_map,
                        type: 'map',
                      }}
                    />
                  </Section>
                ) : (
                  <>
                    <Section
                      maxheight="310px"
                      title="Character Preview"
                      style={{ textAlign: 'center' }}
                    >
                      <ByondUi
                        key={previewKey}
                        height="260px"
                        width="100%"
                        className="ExaminePanel__map"
                        params={{
                          id: assigned_map,
                          type: 'map',
                        }}
                      />
                    </Section>

                    <Section
                      maxheight="310px"
                      title="Headshot"
                      style={{ textAlign: 'center' }}
                    >
                      <img
                        src={
                          tabIndex === 2
                            ? resolveAsset(headshot_nsfw)
                            : resolveAsset(headshot)
                        }
                        height="250px"
                        width="250px"
                      />
                    </Section>
                  </>
                )}
              </Stack.Item>
              <Stack.Item style={{ width: '70%' }}>
                <Box height="610px">
                  <Tabs fluid>
                    <Tabs.Tab
                      selected={tabIndex === 1}
                      onClick={() => setTabIndex(1)}
                    >
                      <Section
                        fitted
                        title={'Flavor Text'}
                        style={{ textAlign: 'center' }}
                      />
                    </Tabs.Tab>
                    <Tabs.Tab
                      selected={tabIndex === 2}
                      onClick={() => setTabIndex(2)}
                    >
                      <Section
                        fitted
                        title={'NSFW (Warning)'}
                        style={{ textAlign: 'center' }}
                      />
                    </Tabs.Tab>
                    <Tabs.Tab
                      selected={tabIndex === 3}
                      onClick={() => setTabIndex(3)}
                    >
                      <Section
                        fitted
                        title={
                          custom_species ? custom_species : 'Unnamed Species'
                        }
                        style={{ textAlign: 'center' }}
                      />
                    </Tabs.Tab>
                  </Tabs>
                  {tabIndex === 1 && (
                    <Section
                      style={{ 'overflow-y': 'scroll' }}
                      fitted
                      preserveWhitespace
                      minHeight="50%"
                      maxHeight="50%"
                      fontSize="14px"
                      lineHeight="1.7"
                      textIndent="3em"
                    >
                      {/* VEILBREAK EDIT START - Flavor text markdown */}
                      {renderFlavorMarkdown(flavor_text)}
                      {/* VEILBREAK EDIT END */}
                    </Section>
                  )}
                  {tabIndex === 2 && (
                    <Section
                      style={{ 'overflow-y': 'scroll' }}
                      fitted
                      preserveWhitespace
                      minHeight="50%"
                      maxHeight="50%"
                      fontSize="14px"
                      lineHeight="1.7"
                      textIndent="3em"
                    >
                      {/* VEILBREAK EDIT START - Flavor text markdown */}
                      {renderFlavorMarkdown(flavor_text_nsfw)}
                      {/* VEILBREAK EDIT END */}
                    </Section>
                  )}
                  {tabIndex === 3 && (
                    <Section
                      style={{ 'overflow-y': 'scroll' }}
                      fitted
                      preserveWhitespace
                      minHeight="50%"
                      maxHeight="50%"
                      fontSize="14px"
                      lineHeight="1.7"
                      textIndent="3em"
                    >
                      {custom_species
                        ? /* VEILBREAK EDIT - Flavor text markdown */ renderFlavorMarkdown(custom_species_lore)
                        : 'Just a normal space dweller.'}
                    </Section>
                  )}
                  <Tabs fluid>
                    <Tabs.Tab
                      selected={lowerTabIndex === 1}
                      onClick={() => setLowerTabIndex(1)}
                    >
                      <Section
                        fitted
                        title={'OOC Notes'}
                        style={{ textAlign: 'center' }}
                      />
                    </Tabs.Tab>
                    <Tabs.Tab
                      selected={lowerTabIndex === 2}
                      onClick={() => setLowerTabIndex(2)}
                    >
                      <Section
                        fitted
                        title={'Character Advert'}
                        style={{ textAlign: 'center' }}
                      />
                    </Tabs.Tab>
                  </Tabs>
                  {lowerTabIndex === 1 && (
                    <Section
                      style={{ 'overflow-y': 'scroll' }}
                      preserveWhitespace
                      fitted
                      minHeight="35%"
                      maxHeight="35%"
                      fontSize="14px"
                      lineHeight="1.5"
                    >
                      {/* VEILBREAK EDIT START - Flavor text markdown */}
                      <Stack.Item>{renderFlavorMarkdown(ooc_notes)}</Stack.Item>
                      {/* VEILBREAK EDIT END */}
                    </Section>
                  )}
                  {lowerTabIndex === 2 && (
                    <Section
                      style={{ 'overflow-y': 'scroll' }}
                      preserveWhitespace
                      fitted
                      minHeight="35%"
                      maxHeight="35%"
                      fontSize="14px"
                      lineHeight="1.5"
                    >
                      {/* VEILBREAK EDIT START - Flavor text markdown */}
                      <Stack.Item>{renderFlavorMarkdown(character_ad)}</Stack.Item>
                      {/* VEILBREAK EDIT END */}
                    </Section>
                  )}
                </Box>
              </Stack.Item>
            </Stack>
          </>
        ) : (
          <div>
            <Button
              content="Back"
              icon="arrow-left"
              style={{
                position: 'absolute',
                bottom: '10px',
                right: '10px',
                zIndex: 1,
              }}
              onClick={() => handlePageChange(setPage, 'main')}
            />
            {/* VEILBREAK EDIT START - SFW & NSFW Art Reference tabs */}
            <Section>
              {art_ref && art_ref_nsfw_url && (
                <Tabs fluid mb={1}>
                  <Tabs.Tab
                    selected={artRefTab === 'sfw'}
                    onClick={() => setArtRefTab('sfw')}
                  >
                    Standard Reference
                  </Tabs.Tab>
                  <Tabs.Tab
                    selected={artRefTab === 'nsfw'}
                    onClick={() => setArtRefTab('nsfw')}
                  >
                    NSFW Reference
                  </Tabs.Tab>
                </Tabs>
              )}
              <Box>
                <img
                  src={
                    artRefTab === 'nsfw' && art_ref_nsfw_url
                      ? art_ref_nsfw_url
                      : data.art_ref
                  }
                  style={{
                    height: 'auto',
                    maxHeight: '600px',
                    width: '100%',
                    objectFit: 'contain',
                  }}
                />
              </Box>
            </Section>
            {/* VEILBREAK EDIT END */}
          </div>
        )}
      </Window.Content>
    </Window>
  );
};
