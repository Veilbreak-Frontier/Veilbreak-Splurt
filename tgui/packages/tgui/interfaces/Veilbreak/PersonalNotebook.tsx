import { useEffect, useState } from 'react';
import {
  Box,
  Button,
  Divider,
  Flex,
  Input,
  NoticeBox,
  Section,
  Stack,
  TextArea,
} from 'tgui-core/components';
import { useBackend } from '../../backend';
import { Window } from '../../layouts';
import { renderFlavorMarkdown } from './FlavorMarkdown/flavorMarkdown';

type NotebookPage = {
  title: string;
  content: string;
  author: string;
  guest: boolean;
};

type PersonalNotebookData = {
  title: string;
  owner_name: string;
  is_owner: boolean;
  cover_style: string;
  allow_guest_notes: boolean;
  current_page: number;
  max_page_length: number;
  pages: NotebookPage[];
};

const COVER_OPTIONS = [
  { id: 'album', label: 'Classic', color: '#8c6239' },
  { id: 'album_blue', label: 'Navy', color: '#3b6ea5' },
  { id: 'album_red', label: 'Crimson', color: '#a53b3b' },
  { id: 'album_green', label: 'Forest', color: '#3b7a4b' },
];

export const PersonalNotebook = () => {
  const { act, data } = useBackend<PersonalNotebookData>();
  const {
    title,
    owner_name,
    is_owner,
    cover_style,
    allow_guest_notes,
    current_page,
    max_page_length,
    pages = [],
  } = data;

  const safeIndex = Math.min(Math.max(1, current_page), Math.max(1, pages.length));
  const activePage = pages[safeIndex - 1] || {
    title: 'Notes',
    content: '',
    author: owner_name,
    guest: false,
  };

  const canEditActive =
    is_owner || (allow_guest_notes && activePage.guest);

  const [mode, setMode] = useState<'read' | 'edit'>('read');
  const [draftTitle, setDraftTitle] = useState(activePage.title);
  const [draftContent, setDraftContent] = useState(activePage.content);
  const [showPreview, setShowPreview] = useState(false);
  const [showHelp, setShowHelp] = useState(false);
  const [editingBookTitle, setEditingBookTitle] = useState(false);
  const [bookTitleDraft, setBookTitleDraft] = useState(title);

  useEffect(() => {
    setDraftTitle(activePage.title);
    setDraftContent(activePage.content);
    setShowPreview(false);
  }, [safeIndex, activePage.title, activePage.content]);

  useEffect(() => {
    setBookTitleDraft(title);
  }, [title]);

  const handleSave = () => {
    act('save_page', {
      index: safeIndex,
      title: draftTitle,
      content: draftContent,
    });
    setMode('read');
    setShowPreview(false);
  };

  return (
    <Window width={780} height={560}>
      <Window.Content>
        <Flex height="100%" gap={1}>
          {/* Left Endless Page Index Sidebar */}
          <Flex.Item width="220px">
            <Section
              fill
              scrollable
              title={`Pages (${pages.length})`}
              buttons={
                (is_owner || allow_guest_notes) && (
                  <Button
                    icon="plus"
                    tooltip="Add New Page"
                    onClick={() => {
                      act('add_page');
                      setMode('edit');
                    }}
                  />
                )
              }
            >
              <Stack vertical fill>
                {pages.map((page, idx) => {
                  const pageNum = idx + 1;
                  const selected = pageNum === safeIndex;
                  return (
                    <Stack.Item key={pageNum}>
                      <Button
                        fluid
                        selected={selected}
                        color={page.guest ? 'teal' : undefined}
                        icon={page.guest ? 'feather-alt' : 'file-alt'}
                        onClick={() => {
                          act('select_page', { index: pageNum });
                          setMode('read');
                        }}
                      >
                        <Box
                          style={{
                            overflow: 'hidden',
                            textOverflow: 'ellipsis',
                            whiteSpace: 'nowrap',
                          }}
                        >
                          {pageNum}. {page.title || 'Untitled'}
                        </Box>
                      </Button>
                    </Stack.Item>
                  );
                })}
                <Stack.Item grow />
                {is_owner && (
                  <>
                    <Divider />
                    <Stack.Item>
                      <Box fontSize="11px" color="label" mb={0.5}>
                        Cover Style
                      </Box>
                      <Stack>
                        {COVER_OPTIONS.map((opt) => (
                          <Stack.Item key={opt.id} grow>
                            <Button
                              fluid
                              textAlign="center"
                              selected={cover_style === opt.id}
                              tooltip={opt.label}
                              onClick={() =>
                                act('set_cover', { style: opt.id })
                              }
                            >
                              <Box
                                inline
                                width="10px"
                                height="10px"
                                style={{
                                  backgroundColor: opt.color,
                                  borderRadius: '2px',
                                }}
                              />
                            </Button>
                          </Stack.Item>
                        ))}
                      </Stack>
                    </Stack.Item>
                    <Stack.Item mt={0.5}>
                      <Button
                        fluid
                        icon={allow_guest_notes ? 'lock-open' : 'lock'}
                        color={allow_guest_notes ? 'good' : undefined}
                        onClick={() => act('toggle_guest_notes')}
                      >
                        {allow_guest_notes
                          ? 'Guest Notes: Open'
                          : 'Guest Notes: Locked'}
                      </Button>
                    </Stack.Item>
                  </>
                )}
              </Stack>
            </Section>
          </Flex.Item>

          {/* Right Page Reader / Editor */}
          <Flex.Item grow>
            <Section
              fill
              scrollable
              title={
                editingBookTitle && is_owner ? (
                  <Stack align="center">
                    <Stack.Item>
                      <Input
                        width="220px"
                        value={bookTitleDraft}
                        maxLength={42}
                        onChange={(value) => setBookTitleDraft(value)}
                      />
                    </Stack.Item>
                    <Stack.Item>
                      <Button
                        icon="check"
                        color="good"
                        onClick={() => {
                          act('rename_notebook', { title: bookTitleDraft });
                          setEditingBookTitle(false);
                        }}
                      />
                    </Stack.Item>
                  </Stack>
                ) : (
                  <Stack align="center">
                    <Stack.Item>{title}</Stack.Item>
                    {is_owner && (
                      <Stack.Item>
                        <Button
                          icon="pen"
                          tooltip="Rename Notebook"
                          onClick={() => setEditingBookTitle(true)}
                        />
                      </Stack.Item>
                    )}
                  </Stack>
                )
              }
              buttons={
                <Stack>
                  {is_owner && (
                    <>
                      <Stack.Item>
                        <Button
                          icon="arrow-up"
                          tooltip="Move Page Up"
                          disabled={safeIndex <= 1}
                          onClick={() =>
                            act('move_page', { index: safeIndex, dir: -1 })
                          }
                        />
                      </Stack.Item>
                      <Stack.Item>
                        <Button
                          icon="arrow-down"
                          tooltip="Move Page Down"
                          disabled={safeIndex >= pages.length}
                          onClick={() =>
                            act('move_page', { index: safeIndex, dir: 1 })
                          }
                        />
                      </Stack.Item>
                    </>
                  )}
                  <Stack.Item>
                    <Button
                      icon="copy"
                      tooltip="Copy this page onto a loose sheet of paper"
                      onClick={() =>
                        act('tear_out_page', { index: safeIndex })
                      }
                    >
                      Copy to Paper
                    </Button>
                  </Stack.Item>
                  {canEditActive && mode === 'read' && (
                    <Stack.Item>
                      <Button
                        icon="edit"
                        color="good"
                        onClick={() => setMode('edit')}
                      >
                        Edit
                      </Button>
                    </Stack.Item>
                  )}
                  {canEditActive && mode === 'edit' && (
                    <>
                      <Stack.Item>
                        <Button
                          icon="save"
                          color="good"
                          onClick={handleSave}
                        >
                          Save
                        </Button>
                      </Stack.Item>
                      <Stack.Item>
                        <Button
                          icon="times"
                          onClick={() => {
                            setDraftTitle(activePage.title);
                            setDraftContent(activePage.content);
                            setMode('read');
                            setShowPreview(false);
                          }}
                        >
                          Cancel
                        </Button>
                      </Stack.Item>
                    </>
                  )}
                  {is_owner && (
                    <Stack.Item>
                      <Button.Confirm
                        icon="trash"
                        color="bad"
                        tooltip="Clear or Delete Page"
                        onClick={() =>
                          act('delete_page', { index: safeIndex })
                        }
                      />
                    </Stack.Item>
                  )}
                </Stack>
              }
            >
              {!is_owner && (
                <NoticeBox info mb={1}>
                  Viewing {owner_name}&apos;s persistent journal.
                  {allow_guest_notes
                    ? ' Guest notes are enabled — click + to add a signed page.'
                    : ' Only the owner can modify saved pages.'}
                </NoticeBox>
              )}

              {mode === 'edit' && canEditActive ? (
                <Stack vertical fill>
                  <Stack.Item>
                    <Input
                      fluid
                      placeholder="Page title..."
                      value={draftTitle}
                      maxLength={60}
                      onChange={(value) => setDraftTitle(value)}
                    />
                  </Stack.Item>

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
                        {draftContent.length} / {max_page_length}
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

                  <Stack.Item grow>
                    {showPreview ? (
                      <Section
                        minHeight="280px"
                        maxHeight="400px"
                        style={{ overflowY: 'auto' }}
                        fontSize="14px"
                        lineHeight="1.6"
                        preserveWhitespace
                      >
                        {draftContent ? (
                          renderFlavorMarkdown(draftContent)
                        ) : (
                          <Box color="label" italic>
                            Nothing to preview.
                          </Box>
                        )}
                      </Section>
                    ) : (
                      <TextArea
                        fluid
                        height="300px"
                        placeholder="Write your notes here..."
                        value={draftContent}
                        maxLength={max_page_length}
                        onInput={(_, val) => setDraftContent(val)}
                        onChange={(val) => setDraftContent(val)}
                      />
                    )}
                  </Stack.Item>
                </Stack>
              ) : (
                <Box>
                  <Flex justify="space-between" align="center" mb={0.5}>
                    <Box bold fontSize="16px">
                      {activePage.title || 'Untitled'}
                    </Box>
                    {activePage.guest && (
                      <Box fontSize="11px" color="teal">
                        Signed by {activePage.author}
                      </Box>
                    )}
                  </Flex>
                  <Divider />
                  <Box fontSize="14px" lineHeight="1.6" preserveWhitespace>
                    {activePage.content ? (
                      renderFlavorMarkdown(activePage.content)
                    ) : (
                      <Box color="label" italic>
                        (This page is blank.)
                      </Box>
                    )}
                  </Box>
                </Box>
              )}
            </Section>
          </Flex.Item>
        </Flex>
      </Window.Content>
    </Window>
  );
};
