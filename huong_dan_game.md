Tôi muốn tạo một game mini puzzle 2D bằng Flutter + Flame.

Tên tạm của game: SplitMind

## 1. Thể loại game

- Thể loại: Hardcore puzzle, 2D, level-based
- Góc nhìn: màn hình ngang hoặc dọc đều được, ưu tiên đơn giản để làm prototype
- Phong cách: tối giản, dễ nhìn, tập trung gameplay

## 2. Ý tưởng cốt lõi

Game có 2 nhân vật, nhưng người chơi chỉ dùng 1 bộ điều khiển chung để điều khiển cả hai cùng lúc.

Mỗi input của người chơi sẽ tác động lên cả 2 nhân vật, nhưng do vị trí map, vật cản, công tắc, cửa, timing hoặc rule khác nhau, kết quả di chuyển của 2 nhân vật có thể khác nhau.

Mục tiêu của mỗi level là đưa cả 2 nhân vật đến đúng vị trí đích để qua màn.

## 3. Core gameplay

- Có 2 nhân vật: A và B
- Người chơi dùng cùng một input cho cả 2
- Input có thể là:
  - Nút trái
  - Nút phải
  - Nút nhảy
- Cả 2 nhân vật đều nhận input cùng lúc
- Nhưng do level design hoặc rule, chúng có thể:
  - di chuyển đối xứng
  - bị chặn bởi vật cản khác nhau
  - một bên bật công tắc mở cửa cho bên còn lại
  - cần canh thời gian khác nhau để cùng đến đích

## 4. Điều kiện thắng / thua

- Thắng khi cả 2 nhân vật cùng chạm vào vùng Goal tương ứng
- Thua khi:
  - một trong hai rơi xuống hố
  - chạm trap
  - bị kẹt vào trạng thái không thể giải tiếp
- Khi thua thì restart level nhanh

## 5. Phong cách level design

Tôi muốn game theo hướng hardcore puzzle, không phải casual runner.

Các level cần có độ khó tăng dần theo kiểu:

1. Level đầu: dạy người chơi hiểu cơ chế 2 nhân vật dùng chung input
2. Level tiếp: map đối xứng hoặc gần đối xứng
3. Sau đó thêm:
   - switch
   - door
   - spike
   - moving platform
   - timing obstacle
4. Level khó hơn phải có sự lệch giữa 2 bên:
   - lệch địa hình
   - lệch timing
   - lệch vai trò
5. Có thể có level mà A phải đứng giữ công tắc để mở đường cho B

## 6. Rule mong muốn cho prototype

Prototype đầu tiên chỉ cần đơn giản:

- 2 nhân vật hình vuông hoặc sprite đơn giản
- 1 map level cơ bản
- Cùng di chuyển trái/phải
- Có nhảy
- Có collision với platform
- Có 2 Goal
- Có restart level khi chết
- Có thể thêm switch + door nếu được

## 7. Kiến trúc code mong muốn

Hãy tách code rõ ràng, dễ mở rộng:

- main.dart
- game/my_game.dart
- components/player_component.dart
- components/goal_component.dart
- components/platform_component.dart
- components/hazard_component.dart
- components/switch_component.dart
- components/door_component.dart
- models/level_data.dart
- logic/game_rule_engine.dart

## 8. Mong muốn AI hỗ trợ

Hãy giúp tôi:

1. Tạo cấu trúc project cơ bản bằng Flutter + Flame
2. Viết code khung cho game loop
3. Tạo PlayerComponent cho 2 nhân vật
4. Xử lý input chung cho cả 2 nhân vật
5. Tạo một level mẫu đơn giản
6. Viết code dễ đọc, có comment
7. Ưu tiên code chạy được trước, tối ưu sau

## 9. Yêu cầu code

- Dùng Flutter + Flame
- Code ngắn gọn nhưng rõ ràng
- Không cần đồ họa đẹp, chỉ cần prototype
- Có giải thích ngắn mỗi file dùng để làm gì
- Nếu phần nào chưa hoàn chỉnh thì ghi TODO rõ ràng

## 10. Level mẫu mong muốn

Ví dụ level đầu:

- A ở bên trái, B ở bên phải
- Có nền đất, một vài platform
- Mỗi bên có 1 Goal
- Cả 2 cần di chuyển và nhảy đúng để tới Goal
- Input điều khiển chung cho cả 2

Hãy bắt đầu bằng việc tạo code prototype đơn giản nhất có thể, sau đó đề xuất cách mở rộng sang level puzzle phức tạp hơn.
