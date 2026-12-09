import { Socket } from '/phoenix/phoenix.mjs';
import { LiveSocket } from '/live-view/phoenix_live_view.esm.js';
import ArmatureToolbar from '/assets/armature-toolbar.js';
import ArmatureList from '/assets/armature-list.js';
import ArmatureGrid from '/assets/armature-grid.js';
import ArmatureMenu from '/assets/armature-menu.js';
import ArmatureDialog from '/assets/armature-dialog.js';
import ArmatureToasts from '/assets/armature-toasts.js';
import ArmatureTabs from '/assets/armature-tabs.js';
import ArmatureCalendar from '/assets/armature-calendar.js';
import ArmatureDatePicker from '/assets/armature-date-picker.js';
import ArmatureDateTime from '/assets/armature-date-time.js';
import ArmatureCombobox from '/assets/armature-combobox.js';
import ArmatureTree from '/assets/armature-tree.js';
import ArmatureTreegrid from '/assets/armature-treegrid.js';
import ArmatureSearch from '/assets/armature-search.js';
import ArmatureSplitter from '/assets/armature-splitter.js';
import ArmatureSlider from '/assets/armature-slider.js';
import ArmatureFeed from '/assets/armature-feed.js';
import ArmatureConversation from '/assets/armature-conversation.js';
import ArmatureAttachments from '/assets/armature-attachments.js';
import ArmatureComposer from '/assets/armature-composer.js';
import ArmatureTimestamp from '/assets/armature-timestamp.js';
import ArmatureCopy from '/assets/armature-copy.js';
import ArmatureDropZone from '/assets/armature-drop-zone.js';
import ArmatureReorderableList from '/assets/armature-reorderable-list.js';

if (document.querySelector('[data-phx-main]')) {
  const liveSocket = new LiveSocket('/live', Socket, {
    hooks: { ArmatureToolbar, ArmatureList, ArmatureGrid, ArmatureMenu, ArmatureDialog, ArmatureToasts, ArmatureTabs, ArmatureCalendar, ArmatureDatePicker, ArmatureDateTime, ArmatureCombobox, ArmatureTree, ArmatureTreegrid, ArmatureSearch, ArmatureSplitter, ArmatureSlider, ArmatureFeed, ArmatureConversation, ArmatureAttachments, ArmatureComposer, ArmatureTimestamp, ArmatureCopy, ArmatureDropZone, ArmatureReorderableList },
    params: { _csrf_token: document.querySelector('meta[name="csrf-token"]').content },
  });
  liveSocket.connect();
}
