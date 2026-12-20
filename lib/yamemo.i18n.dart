import 'package:i18n_extension/i18n_extension.dart';

extension Localization on String {
  static final _t =
      Translations.byText("en-US") +
      {"en-US": "Add New Category", "ja-JP": "新規カテゴリ追加"} +
      {"en-US": "CANCEL", "ja-JP": "キャンセル"} +
      {"en-US": "DELETE", "ja-JP": "削除"} +
      {"en-US": "Add", "ja-JP": "追加"} +
      {"en-US": "EDIT", "ja-JP": "更新"} +
      {"en-US": "Unexpected Error.", "ja-JP": "予期しないエラーが発生しました"} +
      {
        "en-US": "Could not open your memos.",
        "ja-JP": "メモを開けませんでした",
      } +
      {
        "en-US":
            "Your memos are still on this device. Do not delete the app. "
            "Please restart it and try again.",
        "ja-JP": "メモは端末内に残っています。アプリを削除すると失われるため、削除せずに再起動をお試しください。",
      } +
      {"en-US": "Deleted", "ja-JP": "削除しました"} +
      {
        "en-US": "Are you sure you wish to delete this memo?",
        "ja-JP": "このメモを削除しますか?",
      } +
      {
        "en-US":
            "Are you sure you wish to delete this catgory and all memos in it?",
        "ja-JP": "このカテゴリとカテゴリ内のメモを削除しますか?",
      } +
      {"en-US": "Select Category", "ja-JP": "カテゴリ選択"} +
      {"en-US": "Edit Category", "ja-JP": "カテゴリ編集"} +
      {"en-US": "Position: ", "ja-JP": "タブ位置"} +
      {"en-US": "Name: ", "ja-JP": "名前"} +
      {"en-US": "Confirm", "ja-JP": "確認"} +
      {"en-US": "Backup", "ja-JP": "バックアップ"} +
      {"en-US": "Backup description", "ja-JP": "バックアップとリストアの管理ができます。"} +
      {"en-US": "Create Backup", "ja-JP": "バックアップを作成"} +
      {"en-US": "Restore from Backup", "ja-JP": "バックアップから復元"} +
      {"en-US": "Confirm Restore", "ja-JP": "復元の確認"} +
      {
        "en-US":
            "All current data will be overwritten. Are you sure you want to restore?",
        "ja-JP": "現在のデータは全て上書きされます。本当に復元しますか？",
      } +
      {"en-US": "Backup completed.", "ja-JP": "バックアップが完了しました。"} +
      {
        "en-US": "Backup cancelled. It was not saved.",
        "ja-JP": "バックアップをキャンセルしました。保存されていません。",
      } +
      {
        "en-US":
            "Could not confirm whether the backup was saved. Please check the destination.",
        "ja-JP": "バックアップが保存されたか確認できませんでした。保存先を確認してください。",
      } +
      {"en-US": "Restore completed.", "ja-JP": "復元が完了しました。"} +
      {"en-US": "Restore cancelled.", "ja-JP": "復元がキャンセルされました。"} +
      {
        "en-US": "Failed to restore. The file may be invalid.",
        "ja-JP": "復元に失敗しました。ファイルが不正な可能性があります。",
      } +
      {"en-US": "Restore", "ja-JP": "復元"} +
      {"en-US": "Menu", "ja-JP": "メニュー"} +
      {"en-US": "License", "ja-JP": "ライセンス"} +
      {"en-US": "Enter content", "ja-JP": "内容を入力"} +
      {"en-US": "Untitled", "ja-JP": "無題"} +
      {"en-US": "Done", "ja-JP": "完了"} +
      {"en-US": "No memos yet", "ja-JP": "メモがありません"} +
      {"en-US": "Tap the + button to add one.", "ja-JP": "＋ボタンから追加できます"} +
      {"en-US": "Category", "ja-JP": "カテゴリ"};

  String get i18n => localize(this, _t);
}
