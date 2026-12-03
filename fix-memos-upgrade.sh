#!/bin/bash
# =============================================================
# fix-memos-upgrade.sh  v1.1.0   2026-12-03
# 修复飞牛 fn-memos「Memos 管理」检测不到更新 / 更新 Memos 失败
#
# 菜单（默认）：
#   1) 安装/修复补丁（装 api.cgi + 自检）
#   2) 检查状态（版本 / 补丁 / 检测结果）
#   3) 升级 Memos 到最新版
#   4) 回滚 api.cgi 到原版
#   5) 查看日志
#   6) 使用说明
#   0) 退出
#
# 命令行（兼容旧用法）：
#   sudo bash fix-memos-upgrade.sh             # 安装/修复补丁
#   sudo bash fix-memos-upgrade.sh --check     # 只读体检，不改文件
#   sudo bash fix-memos-upgrade.sh --upgrade   # 修复后立即升级
#   sudo bash fix-memos-upgrade.sh --rollback  # 回滚 api.cgi
#   sudo bash fix-memos-upgrade.sh --menu      # 强制进入菜单
#   sudo bash fix-memos-upgrade.sh --help      # 查看说明
#
# 只动 <app>/ui/api.cgi；--upgrade 之外不碰二进制、数据、附件。
# 应用中心重装/升级 fn-memos 会覆盖 api.cgi，重跑本脚本即可。
# =============================================================

set -u

VERSION="1.1.0"
PATCHED_MD5="3d3a0b8e71cc5d09a4e850e2685b1c11"
API_CGI_B64="IyEvYmluL2Jhc2gKCiMgPT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09CiMg6ISa5pys5ZCN56ewOiBhcGkuY2dpCiMg54mI5pysOiAxLjIuMC1maXgKIyDmj4/ov7A6IE1lbW9zIOS6jOi/m+WItuWNh+e6p+euoeeQhiBBUEkKIyAgICAgICDmj5DkvpvniYjmnKzmo4Dmn6Xlkozkuozov5vliLbljYfnuqfmjqXlj6MKIwojIOS/ruWkjeimgeeCue+8iDIwMjYtMTEtMDfvvIk6CiMgICAxLiBnaXRodWIuY29tIOWcqOmDqOWIhue9kee7nOS4i+iiq+mYu+aWre+8jOeJiOacrOajgOafpeaUueeUqCBhcGkuZ2l0aHViLmNvbe+8jAojICAgICAg5bm25bimIGdoLXByb3h5IOmVnOWDj+S4jui/h+acn+e8k+WtmOWbnumAgOOAggojICAgMi4gTWVtb3Mg6IeqIDI2Lngg6LW35pS555SoIENhbFZlcu+8iHRhZyDlvaLlpoIgMjYuMTEuMO+8jOaXoCB2IOWJjee8gO+8ie+8jAojICAgICAg5pen5q2j5YiZIC9yZWxlYXNlcy90YWcvdlxL4oCmIOawuOi/nOWMuemFjeS4jeWIsO+8jOW3suWFvOWuueaciS/ml6AgdiDliY3nvIDjgIIKIyAgIDMuIDI2Lngg6KaB5rGC5pWw5o2u5bqTIHNjaGVtYSA+PSAwLjMxLjjvvIwwLjI5LzAuMzAg5LiN6IO955u05o6l6Lez77ybCiMgICAgICDoh6rliqjmj5LlhaUgdjAuMzEuMCDov4fmuKHniYjmnKzvvIgwLjI5IC0+IDAuMzEgLT4gMjYueO+8ieOAggojICAgNC4g5LiL6L296LWwIGdoLXByb3h5IC8gZ2hmYXN0IOmVnOWDj++8jFNIQTI1NiDmoKHpqowgKyDkuozov5vliLboh6rmo4DjgIIKIyAgIDUuIOWNh+e6p+WJjeWkh+S7veS6jOi/m+WItuS4juaVsOaNru+8m+avj+auteWNh+e6p+WQjuWBmiAvaGVhbHRoeiDlgaXlurfmo4Dmn6XvvIwKIyAgICAgIOWksei0peiHquWKqOWbnua7mu+8jOS4jeS8muaKiuacjeWKoeWNh+e6p+Wdj+OAggojICAgNi4g5YGc5q2i6L+b56iL5pe25oyJIC9wcm9jIOeyvuehruWMuemFje+8jOmBv+WFjSBwaWQg5paH5Lu25Lii5aSx5a+86Ie05pen6L+b56iL5q6L55WZ44CBCiMgICAgICDmlrDov5vnqIvnq6/lj6PlhrLnqoHljbTor6/miqXmiJDlip/jgIIKIyA9PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT0KCkJJTl9ESVI9Ii92YXIvYXBwcy9mbi1tZW1vcy90YXJnZXQvYmluIgpNRU1PU19CSU49IiR7QklOX0RJUn0vbWVtb3MiClZBUl9ESVI9Ii92YXIvYXBwcy9mbi1tZW1vcy92YXIiCkxPR19GSUxFPSIke1ZBUl9ESVJ9L3VwZ3JhZGUubG9nIgpDQUNIRV9GSUxFPSIke1ZBUl9ESVJ9L2xhdGVzdF9yZWxlYXNlLmNhY2hlIgpDTkZfRklMRT0iL3Zhci9hcHBzL2ZuLW1lbW9zL3RhcmdldC93aXphcmQvaW5zdGFsbC5jbmYiClBJRF9GSUxFPSIke1ZBUl9ESVJ9L2FwcC5waWQiCklORk9fTE9HPSIke1ZBUl9ESVJ9L2luZm8ubG9nIgpEQVRBX0RJUj0iJHtWQVJfRElSfS9kYXRhIgpCQUNLVVBfUk9PVD0iJHtWQVJfRElSfS9iYWNrdXAiCgpSRVBPPSJ1c2VtZW1vcy9tZW1vcyIKVUE9ImZuLW1lbW9zLXVwZ3JhZGVyLzEuMiIKQ0FDSEVfVFRMPTEyMApCUklER0VfVkVSPSIwLjMxLjAiCkJSSURHRV9UQUc9InYwLjMxLjAiCkJSSURHRV9BU1NFVD0ibWVtb3NfMC4zMS4wX2xpbnV4X2FtZDY0LnRhci5neiIKCmV4cG9ydCBQQVRIPSIvdXNyL2xvY2FsL2JpbjovdXNyL2JpbjovYmluIgoKIyDlhajlsYAgc3RkZXJyIOmHjeWumuWQkeWIsCAvZGV2L251bGzvvIzpgb/lhY3plJnor6/ovpPlh7rmsaHmn5MgQ0dJIOWTjeW6lApleGVjIDI+L2Rldi9udWxsCgpMQVRFU1Q9IiIKUkVMX1RBRz0iIgpSRUxfQVNTRVQ9IiIKUkVMX1NPVVJDRT0iIgoKU1RBUlRFRF9QSUQ9IiIKV09SS19ESVI9IiIKClNfVEFHPSgpClNfVkVSPSgpClNfQVNTRVQ9KCkKU19CSU49KCkKU19ESVI9KCkKCmxvZygpIHsKICAgIG1rZGlyIC1wICIkKGRpcm5hbWUgIiRMT0dfRklMRSIpIiAyPi9kZXYvbnVsbAogICAgZWNobyAiWyQoZGF0ZSAnKyVZLSVtLSVkICVIOiVNOiVTJyldICQqIiA+PiAiJExPR19GSUxFIiAyPi9kZXYvbnVsbAp9CgpvdXRwdXRfanNvbigpIHsKICAgIGVjaG8gIkNvbnRlbnQtVHlwZTogYXBwbGljYXRpb24vanNvbjsgY2hhcnNldD11dGYtOCIKICAgIGVjaG8gIiIKICAgIGVjaG8gIiQxIgp9CgpjbGVhbnVwX3dvcmsoKSB7CiAgICBpZiBbIC1uICIkV09SS19ESVIiIF0gJiYgWyAtZCAiJFdPUktfRElSIiBdOyB0aGVuCiAgICAgICAgcm0gLXJmICIkV09SS19ESVIiCiAgICBmaQp9CgojIC0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLQojIOeJiOacrOW3peWFtwojIC0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLQoKZ2V0X2N1cnJlbnRfdmVyc2lvbigpIHsKICAgIGlmIFsgLWYgIiRNRU1PU19CSU4iIF0gJiYgWyAteCAiJE1FTU9TX0JJTiIgXTsgdGhlbgogICAgICAgIHRpbWVvdXQgMTAgIiRNRU1PU19CSU4iIHZlcnNpb24gMj4vZGV2L251bGwgXAogICAgICAgICAgICB8IGhlYWQgLTEgXAogICAgICAgICAgICB8IGdyZXAgLW9FICdbMC05XSsoXC5bMC05XSspKycgXAogICAgICAgICAgICB8IGhlYWQgLTEKICAgIGVsc2UKICAgICAgICBsb2cgIm1lbW9zIGJpbmFyeSBub3QgZm91bmQgYXQgJE1FTU9TX0JJTiIKICAgIGZpCn0KCiMgJDEg5piv5ZCm5q+UICQyIOaWsAp2ZXJzaW9uX25ld2VyKCkgewogICAgbG9jYWwgY2FuZD0iJDEiIGN1cj0iJDIiCiAgICBbIC1uICIkY2FuZCIgXSAmJiBbIC1uICIkY3VyIiBdIHx8IHJldHVybiAxCiAgICBbICIkY2FuZCIgPSAiJGN1ciIgXSAmJiByZXR1cm4gMQogICAgWyAiJChwcmludGYgJyVzXG4lc1xuJyAiJGNhbmQiICIkY3VyIiB8IHNvcnQgLVYgfCB0YWlsIC1uMSkiID0gIiRjYW5kIiBdCn0KCiMgJDEg5piv5ZCm5q+UICQyIOaXpwp2ZXJzaW9uX2x0KCkgewogICAgbG9jYWwgYT0iJDEiIGI9IiQyIgogICAgWyAtbiAiJGEiIF0gJiYgWyAtbiAiJGIiIF0gfHwgcmV0dXJuIDEKICAgIFsgIiRhIiA9ICIkYiIgXSAmJiByZXR1cm4gMQogICAgWyAiJChwcmludGYgJyVzXG4lc1xuJyAiJGEiICIkYiIgfCBzb3J0IC1WIHwgdGFpbCAtbjEpIiA9ICIkYiIgXQp9CgojIC0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLQojIOeJiOacrOe8k+WtmO+8iOmBv+WFjemikee5geivt+axgiBHaXRIdWIgQVBJIOinpuWPkSA2MCDmrKEv5bCP5pe26ZmQ5rWB77yJCiMgLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tCgpjYWNoZV9yZWFkKCkgewogICAgQ0FDSEVfVFM9IiIKICAgIENBQ0hFX1RBRz0iIgogICAgQ0FDSEVfVkVSPSIiCiAgICBDQUNIRV9BU1NFVD0iIgogICAgWyAtciAiJENBQ0hFX0ZJTEUiIF0gfHwgcmV0dXJuIDEKICAgIElGUz0nfCcgcmVhZCAtciBDQUNIRV9UUyBDQUNIRV9UQUcgQ0FDSEVfVkVSIENBQ0hFX0FTU0VUIDwgIiRDQUNIRV9GSUxFIgogICAgWyAtbiAiJENBQ0hFX1ZFUiIgXSB8fCByZXR1cm4gMQogICAgcmV0dXJuIDAKfQoKY2FjaGVfd3JpdGUoKSB7CiAgICBta2RpciAtcCAiJChkaXJuYW1lICIkQ0FDSEVfRklMRSIpIiAyPi9kZXYvbnVsbAogICAgcHJpbnRmICclc3wlc3wlc3wlc1xuJyAiJChkYXRlICslcykiICIkUkVMX1RBRyIgIiRMQVRFU1QiICIkUkVMX0FTU0VUIiA+ICIkQ0FDSEVfRklMRSIgMj4vZGV2L251bGwKfQoKIyAtLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0KIyDmnIDmlrDniYjmnKzojrflj5YKIyAtLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0KCnBhcnNlX3JlbGVhc2VfanNvbigpIHsKICAgIGxvY2FsIGpzb249IiQxIgogICAgbG9jYWwgcmF3X3RhZyByYXdfYXNzZXQKCiAgICBpZiBjb21tYW5kIC12IGpxID4vZGV2L251bGwgMj4mMTsgdGhlbgogICAgICAgIHJhd190YWc9JChwcmludGYgJyVzJyAiJGpzb24iIHwganEgLXIgJy50YWdfbmFtZSAvLyBlbXB0eScgMj4vZGV2L251bGwgfCBoZWFkIC0xKQogICAgICAgIHJhd19hc3NldD0kKHByaW50ZiAnJXMnICIkanNvbiIgfCBqcSAtciAnLmFzc2V0c1tdPyB8IHNlbGVjdCgubmFtZSB8IHRlc3QoImxpbnV4X2FtZDY0XFwudGFyXFwuZ3okIikpIHwgLm5hbWUnIDI+L2Rldi9udWxsIHwgaGVhZCAtMSkKICAgIGVsc2UKICAgICAgICByYXdfdGFnPSQocHJpbnRmICclcycgIiRqc29uIiB8IGdyZXAgLW9QICcidGFnX25hbWUiXHMqOlxzKiJcS1teIl0rJyB8IGhlYWQgLTEpCiAgICAgICAgcmF3X2Fzc2V0PSQocHJpbnRmICclcycgIiRqc29uIiB8IGdyZXAgLW9QICcibmFtZSJccyo6XHMqIlxLbWVtb3NfW14iXSpsaW51eF9hbWQ2NFwudGFyXC5neicgfCBoZWFkIC0xKQogICAgZmkKCiAgICAjIOa4hea0lyB0YWfvvIzlj6rkv53nlZnlronlhajlrZfnrKbvvIzpmLLmraLmi7zov5sgVVJMIOaXtuazqOWFpQogICAgcmF3X3RhZz0kKHByaW50ZiAnJXMnICIkcmF3X3RhZyIgfCB0ciAtZCAnIFxyXG4nIHwgZ3JlcCAtb0UgJ15bQS1aYS16MC05Ll8tXSskJyB8IGhlYWQgLTEpCiAgICBbIC1uICIkcmF3X3RhZyIgXSB8fCByZXR1cm4gMQoKICAgIFJFTF9UQUc9IiRyYXdfdGFnIgogICAgTEFURVNUPSQocHJpbnRmICclcycgIiRSRUxfVEFHIiB8IHNlZCAncy9eW3ZWXS8vJyB8IGdyZXAgLW9FICdbMC05XSsoXC5bMC05XSspKycgfCBoZWFkIC0xKQogICAgWyAtbiAiJExBVEVTVCIgXSB8fCByZXR1cm4gMQoKICAgIGlmIFsgLW4gIiRyYXdfYXNzZXQiIF07IHRoZW4KICAgICAgICBSRUxfQVNTRVQ9IiRyYXdfYXNzZXQiCiAgICBlbHNlCiAgICAgICAgUkVMX0FTU0VUPSJtZW1vc18ke0xBVEVTVH1fbGludXhfYW1kNjQudGFyLmd6IgogICAgZmkKICAgIHJldHVybiAwCn0KCnBhcnNlX3JlbGVhc2VfcGFnZSgpIHsKICAgIGxvY2FsIHBhZ2U9IiQxIiB0YWcKICAgIHRhZz0kKHByaW50ZiAnJXMnICIkcGFnZSIgXAogICAgICAgIHwgZ3JlcCAtb0UgJ3JlbGVhc2VzL3RhZy9bQS1aYS16MC05Ll8tXSsnIFwKICAgICAgICB8IGhlYWQgLTEgXAogICAgICAgIHwgc2VkICdzIy4qLyMjJykKICAgIHRhZz0kKHByaW50ZiAnJXMnICIkdGFnIiB8IGdyZXAgLW9FICdeW0EtWmEtejAtOS5fLV0rJCcgfCBoZWFkIC0xKQogICAgWyAtbiAiJHRhZyIgXSB8fCByZXR1cm4gMQoKICAgIFJFTF9UQUc9IiR0YWciCiAgICBMQVRFU1Q9JChwcmludGYgJyVzJyAiJFJFTF9UQUciIHwgc2VkICdzL15bdlZdLy8nIHwgZ3JlcCAtb0UgJ1swLTldKyhcLlswLTldKykrJyB8IGhlYWQgLTEpCiAgICBbIC1uICIkTEFURVNUIiBdIHx8IHJldHVybiAxCiAgICBSRUxfQVNTRVQ9Im1lbW9zXyR7TEFURVNUfV9saW51eF9hbWQ2NC50YXIuZ3oiCiAgICByZXR1cm4gMAp9CgpmZXRjaF91cmwoKSB7CiAgICBjdXJsIC1mc1NMIC0tY29ubmVjdC10aW1lb3V0IDEwIC0tbWF4LXRpbWUgMjUgLS1yZXRyeSAxIC1BICIkVUEiICIkMSIKfQoKZmV0Y2hfbGF0ZXN0KCkgewogICAgTEFURVNUPSIiCiAgICBSRUxfVEFHPSIiCiAgICBSRUxfQVNTRVQ9IiIKICAgIFJFTF9TT1VSQ0U9IiIKCiAgICAjIDEpIOe8k+WtmOS7jeaWsOmynOWImeebtOaOpeeUqO+8jOmhtemdouenkuW8gAogICAgaWYgY2FjaGVfcmVhZCAmJiBbIC1uICIkQ0FDSEVfVFMiIF07IHRoZW4KICAgICAgICBpZiBbICQoKCAkKGRhdGUgKyVzKSAtIENBQ0hFX1RTICkpIC1sdCAiJENBQ0hFX1RUTCIgXSAmJiBbIC1uICIkQ0FDSEVfVkVSIiBdOyB0aGVuCiAgICAgICAgICAgIExBVEVTVD0iJENBQ0hFX1ZFUiIKICAgICAgICAgICAgUkVMX1RBRz0iJHtDQUNIRV9UQUc6LSRDQUNIRV9WRVJ9IgogICAgICAgICAgICBSRUxfQVNTRVQ9IiR7Q0FDSEVfQVNTRVQ6LW1lbW9zXyR7Q0FDSEVfVkVSfV9saW51eF9hbWQ2NC50YXIuZ3p9IgogICAgICAgICAgICBSRUxfU09VUkNFPSJjYWNoZSIKICAgICAgICAgICAgbG9nICJsYXRlc3QgZnJvbSBmcmVzaCBjYWNoZTogJExBVEVTVCIKICAgICAgICAgICAgcmV0dXJuIDAKICAgICAgICBmaQogICAgZmkKCiAgICBsb2NhbCBqc29uIHBhZ2UKCiAgICAjIDIpIEdpdEh1YiBBUEnvvIjlm73lhoXpgJrluLjlj6/ovr7vvIzkuI4gZ2l0aHViLmNvbSDkuI3lkIznur/ot6/vvIkKICAgIGlmIGpzb249JChmZXRjaF91cmwgImh0dHBzOi8vYXBpLmdpdGh1Yi5jb20vcmVwb3MvJHtSRVBPfS9yZWxlYXNlcy9sYXRlc3QiKSBcCiAgICAgICAgJiYgcGFyc2VfcmVsZWFzZV9qc29uICIkanNvbiI7IHRoZW4KICAgICAgICBSRUxfU09VUkNFPSJhcGkuZ2l0aHViLmNvbSIKICAgICAgICBsb2cgImxhdGVzdCBmcm9tIGFwaTogJExBVEVTVCAodGFnPSRSRUxfVEFHKSIKICAgICAgICBjYWNoZV93cml0ZQogICAgICAgIHJldHVybiAwCiAgICBmaQoKICAgICMgMykg6ZWc5YOP6L2s5Y+R55qEIEdpdEh1YiBBUEkKICAgIGlmIGpzb249JChmZXRjaF91cmwgImh0dHBzOi8vZ2gtcHJveHkuY29tL2h0dHBzOi8vYXBpLmdpdGh1Yi5jb20vcmVwb3MvJHtSRVBPfS9yZWxlYXNlcy9sYXRlc3QiKSBcCiAgICAgICAgJiYgcGFyc2VfcmVsZWFzZV9qc29uICIkanNvbiI7IHRoZW4KICAgICAgICBSRUxfU09VUkNFPSJnaC1wcm94eS9hcGkiCiAgICAgICAgbG9nICJsYXRlc3QgZnJvbSBnaC1wcm94eSBhcGk6ICRMQVRFU1QgKHRhZz0kUkVMX1RBRykiCiAgICAgICAgY2FjaGVfd3JpdGUKICAgICAgICByZXR1cm4gMAogICAgZmkKCiAgICAjIDQpIOmVnOWDj+i9rOWPkeeahCByZWxlYXNlcy9sYXRlc3Qg6aG16Z2iCiAgICBpZiBwYWdlPSQoZmV0Y2hfdXJsICJodHRwczovL2doLXByb3h5LmNvbS9odHRwczovL2dpdGh1Yi5jb20vJHtSRVBPfS9yZWxlYXNlcy9sYXRlc3QiKSBcCiAgICAgICAgJiYgcGFyc2VfcmVsZWFzZV9wYWdlICIkcGFnZSI7IHRoZW4KICAgICAgICBSRUxfU09VUkNFPSJnaC1wcm94eS9wYWdlIgogICAgICAgIGxvZyAibGF0ZXN0IGZyb20gZ2gtcHJveHkgcGFnZTogJExBVEVTVCAodGFnPSRSRUxfVEFHKSIKICAgICAgICBjYWNoZV93cml0ZQogICAgICAgIHJldHVybiAwCiAgICBmaQoKICAgICMgNSkgZ2l0aHViLmNvbSDnm7Tov57vvIjnvZHnu5zlpb3ml7blj6/nlKjvvIkKICAgIGlmIHBhZ2U9JChjdXJsIC1mc1NMIC0tY29ubmVjdC10aW1lb3V0IDggLS1tYXgtdGltZSAyMCAtQSAiJFVBIiAiaHR0cHM6Ly9naXRodWIuY29tLyR7UkVQT30vcmVsZWFzZXMvbGF0ZXN0IikgXAogICAgICAgICYmIHBhcnNlX3JlbGVhc2VfcGFnZSAiJHBhZ2UiOyB0aGVuCiAgICAgICAgUkVMX1NPVVJDRT0iZ2l0aHViLmNvbSIKICAgICAgICBsb2cgImxhdGVzdCBmcm9tIGdpdGh1Yi5jb206ICRMQVRFU1QgKHRhZz0kUkVMX1RBRykiCiAgICAgICAgY2FjaGVfd3JpdGUKICAgICAgICByZXR1cm4gMAogICAgZmkKCiAgICAjIDYpIOWFqOmDqOWksei0peaXtumAgOWbnui/h+acn+e8k+WtmAogICAgaWYgWyAtbiAiJENBQ0hFX1ZFUiIgXTsgdGhlbgogICAgICAgIExBVEVTVD0iJENBQ0hFX1ZFUiIKICAgICAgICBSRUxfVEFHPSIke0NBQ0hFX1RBRzotJENBQ0hFX1ZFUn0iCiAgICAgICAgUkVMX0FTU0VUPSIke0NBQ0hFX0FTU0VUOi1tZW1vc18ke0NBQ0hFX1ZFUn1fbGludXhfYW1kNjQudGFyLmd6fSIKICAgICAgICBSRUxfU09VUkNFPSJzdGFsZS1jYWNoZSIKICAgICAgICBsb2cgImFsbCBzb3VyY2VzIGZhaWxlZCwgdXNpbmcgc3RhbGUgY2FjaGU6ICRMQVRFU1QiCiAgICAgICAgcmV0dXJuIDAKICAgIGZpCgogICAgbG9nICJhbGwgdmVyc2lvbiBzb3VyY2VzIGZhaWxlZCIKICAgIHJldHVybiAxCn0KCiMgLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tCiMg5LiL6L295LiO5qCh6aqM77yI5pSv5oyB5Lu75oSPIHRhZyAvIOeJiOacrO+8iQojIC0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLQoKZG93bmxvYWRfYXNzZXQoKSB7CiAgICBsb2NhbCB0YWc9IiQxIiB2ZXI9IiQyIiBhc3NldD0iJDMiIHdvcms9IiQ0IgogICAgbG9jYWwgYXJjaGl2ZT0iJHdvcmsvbWVtb3MudGFyLmd6IgogICAgbG9jYWwgc3Vtcz0iJHdvcmsvY2hlY2tzdW1zLnR4dCIKICAgIGxvY2FsIHBhdGg9Imh0dHBzOi8vZ2l0aHViLmNvbS8ke1JFUE99L3JlbGVhc2VzL2Rvd25sb2FkLyR7dGFnfS8ke2Fzc2V0fSIKICAgIGxvY2FsIHVybHM9KAogICAgICAgICJodHRwczovL2doLXByb3h5LmNvbS8ke3BhdGh9IgogICAgICAgICJodHRwczovL2doZmFzdC50b3AvJHtwYXRofSIKICAgICAgICAiJHtwYXRofSIKICAgICkKICAgIGxvY2FsIHUgd2FudCBnb3QKCiAgICBta2RpciAtcCAiJHdvcmsiIDI+L2Rldi9udWxsCgogICAgIyBjaGVja3N1bXMudHh0IOWPr+mAie+8jOaLv+S4jeWIsOWwseWPquWBmiB0YXIgKyDniYjmnKzmoKHpqowKICAgIGN1cmwgLWZzU0wgLS1jb25uZWN0LXRpbWVvdXQgOCAtLW1heC10aW1lIDQwIC1BICIkVUEiIFwKICAgICAgICAiaHR0cHM6Ly9naC1wcm94eS5jb20vaHR0cHM6Ly9naXRodWIuY29tLyR7UkVQT30vcmVsZWFzZXMvZG93bmxvYWQvJHt0YWd9L2NoZWNrc3Vtcy50eHQiIFwKICAgICAgICAtbyAiJHN1bXMiIDI+L2Rldi9udWxsCgogICAgZm9yIHUgaW4gIiR7dXJsc1tAXX0iOyBkbwogICAgICAgIGxvZyAiZG93bmxvYWQgdHJ5ICgkdGFnKTogJHUiCiAgICAgICAgcm0gLWYgIiRhcmNoaXZlIiAiJGFyY2hpdmUucGFydCIKCiAgICAgICAgaWYgISBjdXJsIC1mc1NMIC0tY29ubmVjdC10aW1lb3V0IDE1IC0tbWF4LXRpbWUgNDIwIC0tcmV0cnkgMSAtQSAiJFVBIiAiJHUiIC1vICIkYXJjaGl2ZS5wYXJ0IjsgdGhlbgogICAgICAgICAgICBsb2cgImRvd25sb2FkIGZhaWxlZDogJHUiCiAgICAgICAgICAgIGNvbnRpbnVlCiAgICAgICAgZmkKCiAgICAgICAgaWYgISB0YXIgLXR6ZiAiJGFyY2hpdmUucGFydCIgMj4vZGV2L251bGwgfCBncmVwIC1xeCAibWVtb3MiOyB0aGVuCiAgICAgICAgICAgIGxvZyAiYXJjaGl2ZSBpbnZhbGlkIChubyBtZW1vcyBlbnRyeSk6ICR1IgogICAgICAgICAgICBybSAtZiAiJGFyY2hpdmUucGFydCIKICAgICAgICAgICAgY29udGludWUKICAgICAgICBmaQoKICAgICAgICBpZiBbIC1zICIkc3VtcyIgXTsgdGhlbgogICAgICAgICAgICB3YW50PSQoZ3JlcCAiICR7YXNzZXR9XCQiICIkc3VtcyIgfCBhd2sgJ3twcmludCAkMX0nIHwgaGVhZCAtMSkKICAgICAgICAgICAgZ290PSQoc2hhMjU2c3VtICIkYXJjaGl2ZS5wYXJ0IiB8IGF3ayAne3ByaW50ICQxfScpCiAgICAgICAgICAgIGlmIFsgLW4gIiR3YW50IiBdICYmIFsgIiR3YW50IiAhPSAiJGdvdCIgXTsgdGhlbgogICAgICAgICAgICAgICAgbG9nICJzaGEyNTYgbWlzbWF0Y2ggZnJvbSAkdSAod2FudD0kd2FudCBnb3Q9JGdvdCkiCiAgICAgICAgICAgICAgICBybSAtZiAiJGFyY2hpdmUucGFydCIKICAgICAgICAgICAgICAgIGNvbnRpbnVlCiAgICAgICAgICAgIGZpCiAgICAgICAgICAgIFsgLW4gIiR3YW50IiBdICYmIGxvZyAic2hhMjU2IG9rOiAkZ290IgogICAgICAgIGZpCgogICAgICAgIG12ICIkYXJjaGl2ZS5wYXJ0IiAiJGFyY2hpdmUiCiAgICAgICAgbG9nICJkb3dubG9hZCBvayAoJHRhZyk6ICR1IgogICAgICAgIHJldHVybiAwCiAgICBkb25lCgogICAgcmV0dXJuIDEKfQoKcHJlcGFyZV9zdGFnZSgpIHsKICAgIGxvY2FsIHZlcj0iJDEiIHdvcms9IiQyIgogICAgbG9jYWwgdgoKICAgIHJtIC1yZiAiJHt3b3JrfS94IgogICAgbWtkaXIgLXAgIiR7d29ya30veCIgfHwgcmV0dXJuIDEKCiAgICBpZiAhIHRhciAteHpmICIke3dvcmt9L21lbW9zLnRhci5neiIgLUMgIiR7d29ya30veCIgbWVtb3MgMj4vZGV2L251bGw7IHRoZW4KICAgICAgICBsb2cgImV4dHJhY3QgZmFpbGVkICgkdmVyKSIKICAgICAgICByZXR1cm4gMQogICAgZmkKCiAgICBjaG1vZCAreCAiJHt3b3JrfS94L21lbW9zIiAyPi9kZXYvbnVsbAogICAgdj0kKHRpbWVvdXQgMTUgIiR7d29ya30veC9tZW1vcyIgdmVyc2lvbiAyPi9kZXYvbnVsbCB8IGdyZXAgLW9FICdbMC05XSsoXC5bMC05XSspKycgfCBoZWFkIC0xKQoKICAgIGlmIFsgLXogIiR2IiBdOyB0aGVuCiAgICAgICAgbG9nICJkb3dubG9hZGVkIGJpbmFyeSBjYW5ub3QgcnVuICgkdmVyKSIKICAgICAgICByZXR1cm4gMQogICAgZmkKICAgIGlmIFsgIiR2IiAhPSAiJHZlciIgXTsgdGhlbgogICAgICAgIGxvZyAiYmluYXJ5IHZlcnNpb24gbWlzbWF0Y2g6IGdvdD0kdiB3YW50PSR2ZXIiCiAgICAgICAgcmV0dXJuIDEKICAgIGZpCgogICAgbG9nICJiaW5hcnkgdmVyaWZpZWQ6ICR2IgogICAgcmV0dXJuIDAKfQoKIyAtLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0KIyDov5vnqIvmjqfliLbvvIjpgLvovpHkuI4gY21kL21haW4g5L+d5oyB5LiA6Ie077yJCiMgLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tCgpsb2FkX2NvbmYoKSB7CiAgICBNRU1PU19QT1JUPSI1MjMwIgogICAgTUVNT1NfU1RPUkFHRT0ibG9jYWwiCiAgICBNRU1PU19EU049IiIKICAgIGlmIFsgLXIgIiRDTkZfRklMRSIgXTsgdGhlbgogICAgICAgIC4gIiRDTkZfRklMRSIKICAgIGZpCiAgICBNRU1PU19QT1JUPSIke01FTU9TX1BPUlQ6LTUyMzB9IgogICAgTUVNT1NfU1RPUkFHRT0iJHtNRU1PU19TVE9SQUdFOi1sb2NhbH0iCiAgICBEQVRBX0RJUj0iJHtWQVJfRElSfS9kYXRhIgp9CgpwaWRfYWxpdmUoKSB7CiAgICBbIC1uICIkMSIgXSAmJiBraWxsIC0wICIkMSIgMj4vZGV2L251bGwKfQoKIyDnsr7noa7ljLnphY0gbWVtb3Mg6L+b56iL77ya5ZG95Luk6KGM5LulIE1FTU9TX0JJTiDlvIDlpLQKZmluZF9tZW1vc19waWRzKCkgewogICAgbG9jYWwgZCBjbWQgcGlkCiAgICBmb3IgZCBpbiAvcHJvYy9bMC05XSo7IGRvCiAgICAgICAgcGlkPSIke2QjL3Byb2MvfSIKICAgICAgICBbIC1yICIkZC9jbWRsaW5lIiBdIHx8IGNvbnRpbnVlCiAgICAgICAgY21kPSQodHIgJ1wwJyAnICcgPCAiJGQvY21kbGluZSIgMj4vZGV2L251bGwpCiAgICAgICAgY2FzZSAiJGNtZCIgaW4KICAgICAgICAgICAgIiRNRU1PU19CSU4gIiopIGVjaG8gIiRwaWQiIDs7CiAgICAgICAgZXNhYwogICAgZG9uZQp9Cgpwb3J0X2xpc3RlbmluZygpIHsKICAgIGxvY2FsIHA9IiQxIgogICAgc3MgLWxudCAyPi9kZXYvbnVsbCB8IGF3ayAnTlI+MSB7cHJpbnQgJDR9JyB8IGdyZXAgLXFFICJbOi5dJHtwfVwkIgp9CgpzdG9wX2FwcCgpIHsKICAgIGxvYWRfY29uZgogICAgbG9jYWwgcGlkIHBpZHMgaSBwCgogICAgcGlkcz0iIgoKICAgIGlmIFsgLXIgIiRQSURfRklMRSIgXTsgdGhlbgogICAgICAgIHBpZD0kKGhlYWQgLW4gMSAiJFBJRF9GSUxFIiB8IHRyIC1kICdbOnNwYWNlOl0nKQogICAgICAgIGlmIHBpZF9hbGl2ZSAiJHBpZCI7IHRoZW4KICAgICAgICAgICAgcGlkcz0iJHBpZCIKICAgICAgICBmaQogICAgZmkKCiAgICAjIHBpZCDmlofku7bkuKLlpLEv6L+H5pyf5pe277yM5oyJ5ZG95Luk6KGM57K+56Gu5p+l5om+CiAgICBpZiBbIC16ICIkcGlkcyIgXTsgdGhlbgogICAgICAgIHBpZHM9JChmaW5kX21lbW9zX3BpZHMgfCB0ciAnXG4nICcgJykKICAgIGZpCgogICAgIyDlho3lhZzlupXvvJrmjInnq6/lj6Plj4LmlbDljLnphY0KICAgIGlmIFsgLXogIiRwaWRzIiBdICYmIGNvbW1hbmQgLXYgcGdyZXAgPi9kZXYvbnVsbCAyPiYxOyB0aGVuCiAgICAgICAgcGlkcz0kKHBncmVwIC1mICJtZW1vcyAtLXBvcnQgJHtNRU1PU19QT1JUfSIgMj4vZGV2L251bGwgfCB0ciAnXG4nICcgJykKICAgIGZpCgogICAgbG9nICJzdG9wcGluZyBtZW1vcyAocGlkcz0ke3BpZHM6LW5vbmV9KSIKCiAgICBmb3IgcCBpbiAkcGlkczsgZG8KICAgICAgICBwaWRfYWxpdmUgIiRwIiAmJiBraWxsIC1URVJNICIkcCIgMj4vZGV2L251bGwKICAgIGRvbmUKCiAgICBpPTAKICAgIHdoaWxlIFsgJGkgLWx0IDE1IF07IGRvCiAgICAgICAgbG9jYWwgYW55PSIiCiAgICAgICAgZm9yIHAgaW4gJHBpZHM7IGRvCiAgICAgICAgICAgIHBpZF9hbGl2ZSAiJHAiICYmIGFueT0ieWVzIgogICAgICAgIGRvbmUKICAgICAgICBbIC16ICIkYW55IiBdICYmIGJyZWFrCiAgICAgICAgc2xlZXAgMQogICAgICAgIGk9JCgoaSArIDEpKQogICAgZG9uZQoKICAgIGZvciBwIGluICRwaWRzOyBkbwogICAgICAgIGlmIHBpZF9hbGl2ZSAiJHAiOyB0aGVuCiAgICAgICAgICAgIGxvZyAic2VuZCBLSUxMIHRvIHBpZD0kcCIKICAgICAgICAgICAga2lsbCAtS0lMTCAiJHAiIDI+L2Rldi9udWxsCiAgICAgICAgZmkKICAgIGRvbmUKICAgIHNsZWVwIDEKCiAgICBybSAtZiAiJFBJRF9GSUxFIgoKICAgICMg562J56uv5Y+j55yf5q2j6YeK5pS+77yM6YG/5YWN5paw6L+b56iL57uR5a6a5aSx6LSl5Y206K+v5oql5oiQ5YqfCiAgICBpPTAKICAgIHdoaWxlIHBvcnRfbGlzdGVuaW5nICIkTUVNT1NfUE9SVCIgJiYgWyAkaSAtbHQgMTUgXTsgZG8KICAgICAgICBzbGVlcCAxCiAgICAgICAgaT0kKChpICsgMSkpCiAgICBkb25lCgogICAgaWYgcG9ydF9saXN0ZW5pbmcgIiRNRU1PU19QT1JUIjsgdGhlbgogICAgICAgIGxvZyAicG9ydCAke01FTU9TX1BPUlR9IHN0aWxsIGluIHVzZSBhZnRlciBzdG9wIgogICAgICAgIHJldHVybiAxCiAgICBmaQogICAgcmV0dXJuIDAKfQoKc3RhcnRfYXBwKCkgewogICAgbG9hZF9jb25mCiAgICBsb2NhbCBjbWQgdWlkIGdpZAoKICAgIGNhc2UgIiRNRU1PU19TVE9SQUdFIiBpbgogICAgICAgIG15c3FsKQogICAgICAgICAgICBjbWQ9IiR7TUVNT1NfQklOfSAtLXBvcnQgJHtNRU1PU19QT1JUfSAtLWRhdGEgJHtEQVRBX0RJUn0gLS1kcml2ZXIgbXlzcWwgLS1kc24gXCIke01FTU9TX0RTTn1cIiIKICAgICAgICAgICAgOzsKICAgICAgICBwb3N0Z3JlcykKICAgICAgICAgICAgY21kPSIke01FTU9TX0JJTn0gLS1wb3J0ICR7TUVNT1NfUE9SVH0gLS1kYXRhICR7REFUQV9ESVJ9IC0tZHJpdmVyIHBvc3RncmVzIC0tZHNuIFwiJHtNRU1PU19EU059XCIiCiAgICAgICAgICAgIDs7CiAgICAgICAgKikKICAgICAgICAgICAgY21kPSIke01FTU9TX0JJTn0gLS1wb3J0ICR7TUVNT1NfUE9SVH0gLS1kYXRhICR7REFUQV9ESVJ9IgogICAgICAgICAgICA7OwogICAgZXNhYwoKICAgIGVjaG8gIiQoZGF0ZSAnKyVZLSVtLSVkICVIOiVNOiVTJykgLSBTdGFydGluZyBNZW1vcyAoc3RvcmFnZTogJHtNRU1PU19TVE9SQUdFfSkgLi4uIiA+PiAiJElORk9fTE9HIiAyPi9kZXYvbnVsbAoKICAgICMg5LulIHJvb3Qg6L+Q6KGM5pe26ZmN5p2D5YiwIGZuLW1lbW9z77yM5L+d5oyB5LiO6aOe54mb5bqU55So5Lit5b+D5ZCv5Yqo5pa55byP5LiA6Ie0CiAgICBpZiBbICIkKGlkIC11KSIgPSAiMCIgXSAmJiBpZCBmbi1tZW1vcyA+L2Rldi9udWxsIDI+JjE7IHRoZW4KICAgICAgICB1aWQ9JChpZCAtdSBmbi1tZW1vcykKICAgICAgICBnaWQ9JChpZCAtZyBmbi1tZW1vcykKICAgICAgICBzZXRwcml2IC0tcmV1aWQgIiR1aWQiIC0tcmVnaWQgIiRnaWQiIC0taW5pdC1ncm91cHMgLS0gYmFzaCAtYyAiJGNtZCIgPj4gIiRJTkZPX0xPRyIgMj4mMSAmCiAgICBlbHNlCiAgICAgICAgYmFzaCAtYyAiJGNtZCIgPj4gIiRJTkZPX0xPRyIgMj4mMSAmCiAgICBmaQoKICAgIFNUQVJURURfUElEPSQhCiAgICBwcmludGYgIiVzIiAiJFNUQVJURURfUElEIiA+ICIkUElEX0ZJTEUiCiAgICBlY2hvICIkKGRhdGUgJyslWS0lbS0lZCAlSDolTTolUycpIC0gTWVtb3Mgc3RhcnRlZCB3aXRoIHBpZCAkU1RBUlRFRF9QSUQiID4+ICIkSU5GT19MT0ciIDI+L2Rldi9udWxsCiAgICBsb2cgIm1lbW9zIHN0YXJ0ZWQgcGlkPSRTVEFSVEVEX1BJRCAoJGNtZCkiCn0KCndhaXRfaGVhbHRoeSgpIHsKICAgIGxvYWRfY29uZgogICAgbG9jYWwgaT0wCiAgICB3aGlsZSBbICRpIC1sdCA5MCBdOyBkbwogICAgICAgIGlmIFsgLW4gIiRTVEFSVEVEX1BJRCIgXSAmJiAhIHBpZF9hbGl2ZSAiJFNUQVJURURfUElEIjsgdGhlbgogICAgICAgICAgICBsb2cgInByb2Nlc3MgJFNUQVJURURfUElEIGV4aXRlZCBkdXJpbmcgc3RhcnR1cCIKICAgICAgICAgICAgcmV0dXJuIDEKICAgICAgICBmaQogICAgICAgIGlmIGN1cmwgLWZzUyAtbyAvZGV2L251bGwgLS1tYXgtdGltZSAzICJodHRwOi8vMTI3LjAuMC4xOiR7TUVNT1NfUE9SVH0vaGVhbHRoeiI7IHRoZW4KICAgICAgICAgICAgaWYgWyAtbiAiJFNUQVJURURfUElEIiBdICYmIHBpZF9hbGl2ZSAiJFNUQVJURURfUElEIjsgdGhlbgogICAgICAgICAgICAgICAgbG9nICJoZWFsdGggY2hlY2sgb2sgYWZ0ZXIgJHtpfXMgKHBpZD0kU1RBUlRFRF9QSUQpIgogICAgICAgICAgICAgICAgcmV0dXJuIDAKICAgICAgICAgICAgZmkKICAgICAgICBmaQogICAgICAgIHNsZWVwIDEKICAgICAgICBpPSQoKGkgKyAxKSkKICAgIGRvbmUKICAgIGxvZyAiaGVhbHRoIGNoZWNrIHRpbWVvdXQiCiAgICByZXR1cm4gMQp9CgppbnN0YWxsX2JpbmFyeSgpIHsKICAgIGxvY2FsIHNyYz0iJDEiCiAgICBpbnN0YWxsIC1tIDA3NTUgIiRzcmMiICIkTUVNT1NfQklOIiAyPi9kZXYvbnVsbCB8fCByZXR1cm4gMQogICAgIyByb290IOa1i+ivleaXtuS/neaMgeWxnuS4u+S4jumjnueJm+W6lOeUqOS4gOiHtAogICAgaWYgWyAiJChpZCAtdSkiID0gIjAiIF0gJiYgaWQgZm4tbWVtb3MgPi9kZXYvbnVsbCAyPiYxOyB0aGVuCiAgICAgICAgY2hvd24gZm4tbWVtb3M6Zm4tbWVtb3MgIiRNRU1PU19CSU4iIDI+L2Rldi9udWxsCiAgICBmaQogICAgcmV0dXJuIDAKfQoKYmFja3VwX29yaWdpbmFsKCkgewogICAgbG9jYWwgZGlyPSIkMSIKICAgIG1rZGlyIC1wICIkZGlyIiAyPi9kZXYvbnVsbCB8fCByZXR1cm4gMQoKICAgIFsgLWYgIiRNRU1PU19CSU4iIF0gJiYgY3AgLWEgIiRNRU1PU19CSU4iICIkZGlyL21lbW9zIiAyPi9kZXYvbnVsbAogICAgaWYgWyAtZCAiJERBVEFfRElSIiBdOyB0aGVuCiAgICAgICAgY3AgLWEgIiREQVRBX0RJUiIgIiRkaXIvZGF0YSIgMj4vZGV2L251bGwKICAgICAgICBpZiBbICIkKGlkIC11KSIgPSAiMCIgXSAmJiBpZCBmbi1tZW1vcyA+L2Rldi9udWxsIDI+JjE7IHRoZW4KICAgICAgICAgICAgY2hvd24gLVIgZm4tbWVtb3M6Zm4tbWVtb3MgIiRkaXIvZGF0YSIgMj4vZGV2L251bGwKICAgICAgICBmaQogICAgZmkKICAgIHJldHVybiAwCn0KCnJlc3RvcmVfb3JpZ2luYWwoKSB7CiAgICBsb2NhbCBkaXI9IiQxIgogICAgc3RvcF9hcHAKICAgIFsgLWYgIiRkaXIvbWVtb3MiIF0gJiYgaW5zdGFsbF9iaW5hcnkgIiRkaXIvbWVtb3MiCiAgICBpZiBbIC1kICIkZGlyL2RhdGEiIF07IHRoZW4KICAgICAgICBybSAtcmYgIiREQVRBX0RJUiIKICAgICAgICBjcCAtYSAiJGRpci9kYXRhIiAiJERBVEFfRElSIiAyPi9kZXYvbnVsbAogICAgICAgIGlmIFsgIiQoaWQgLXUpIiA9ICIwIiBdICYmIGlkIGZuLW1lbW9zID4vZGV2L251bGwgMj4mMTsgdGhlbgogICAgICAgICAgICBjaG93biAtUiBmbi1tZW1vczpmbi1tZW1vcyAiJERBVEFfRElSIiAyPi9kZXYvbnVsbAogICAgICAgIGZpCiAgICBmaQogICAgc3RhcnRfYXBwCiAgICB3YWl0X2hlYWx0aHkKfQoKIyAtLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0KIyDkuJrliqEKIyAtLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0KCmNoZWNrX3VwZGF0ZSgpIHsKICAgIGxvZyAiY2hlY2tfdXBkYXRlIGNhbGxlZCIKCiAgICBsb2NhbCBjdXJyZW50IGhhc191cGRhdGU9ImZhbHNlIgogICAgY3VycmVudD0kKGdldF9jdXJyZW50X3ZlcnNpb24pCgogICAgaWYgISBmZXRjaF9sYXRlc3Q7IHRoZW4KICAgICAgICBsb2cgImNoZWNrX3VwZGF0ZTogY2Fubm90IGZldGNoIGxhdGVzdCIKICAgICAgICBvdXRwdXRfanNvbiAie1wiY3VycmVudF92ZXJzaW9uXCI6XCIke2N1cnJlbnR9XCIsXCJsYXRlc3RfdmVyc2lvblwiOlwiXCIsXCJoYXNfdXBkYXRlXCI6ZmFsc2UsXCJlcnJvclwiOlwi5peg5rOV6I635Y+W5pyA5paw54mI5pys77yaR2l0SHViIOS4jumVnOWDj+Wdh+S4jeWPr+i+vu+8jOivt+ajgOafpee9kee7nOOAglwifSIKICAgICAgICByZXR1cm4KICAgIGZpCgogICAgaWYgdmVyc2lvbl9uZXdlciAiJExBVEVTVCIgIiRjdXJyZW50IjsgdGhlbgogICAgICAgIGhhc191cGRhdGU9InRydWUiCiAgICBmaQoKICAgIGxvZyAiY2hlY2sgcmVzdWx0OiBjdXJyZW50PSRjdXJyZW50IGxhdGVzdD0kTEFURVNUIGhhc191cGRhdGU9JGhhc191cGRhdGUgc291cmNlPSRSRUxfU09VUkNFIgogICAgb3V0cHV0X2pzb24gIntcImN1cnJlbnRfdmVyc2lvblwiOlwiJHtjdXJyZW50fVwiLFwibGF0ZXN0X3ZlcnNpb25cIjpcIiR7TEFURVNUfVwiLFwiaGFzX3VwZGF0ZVwiOiR7aGFzX3VwZGF0ZX19Igp9CgpidWlsZF9zdGFnZXMoKSB7CiAgICBsb2NhbCBjdXI9IiQxIgoKICAgIFNfVEFHPSgpCiAgICBTX1ZFUj0oKQogICAgU19BU1NFVD0oKQoKICAgICMgMjYueCDopoHmsYIgc2NoZW1hID49IDAuMzEuOO+8mzAuMzEuMCDkuYvliY3lv4XpobvlhYjov4fmuKEKICAgIGlmIFsgLW4gIiRjdXIiIF0gJiYgdmVyc2lvbl9sdCAiJGN1ciIgIjAuMzEuMCIgJiYgdmVyc2lvbl9uZXdlciAiJExBVEVTVCIgIjAuMzEuMCI7IHRoZW4KICAgICAgICBTX1RBRys9KCIkQlJJREdFX1RBRyIpCiAgICAgICAgU19WRVIrPSgiJEJSSURHRV9WRVIiKQogICAgICAgIFNfQVNTRVQrPSgiJEJSSURHRV9BU1NFVCIpCiAgICAgICAgbG9nICJ1cGdyYWRlIHBhdGg6ICRjdXIgLT4gJEJSSURHRV9WRVIgLT4gJExBVEVTVCIKICAgIGVsc2UKICAgICAgICBsb2cgInVwZ3JhZGUgcGF0aDogJHtjdXI6LeacquefpX0gLT4gJExBVEVTVCIKICAgIGZpCgogICAgU19UQUcrPSgiJFJFTF9UQUciKQogICAgU19WRVIrPSgiJExBVEVTVCIpCiAgICBTX0FTU0VUKz0oIiRSRUxfQVNTRVQiKQp9Cgpkb191cGdyYWRlKCkgewogICAgbG9nICJkb191cGdyYWRlIGNhbGxlZCIKCiAgICBsb2NhbCBjdXJyZW50IHdvcmsgb3JpZ19iYWNrdXAgaSB0b3RhbCBwcmV2X2JpbiBkaXIgc3RhZ2Vfb2sKCiAgICBpZiAhIGZldGNoX2xhdGVzdDsgdGhlbgogICAgICAgIG91dHB1dF9qc29uICd7InN1Y2Nlc3MiOmZhbHNlLCJtZXNzYWdlIjoi5peg5rOV6I635Y+W5pyA5paw54mI5pys77yaR2l0SHViIOS4jumVnOWDj+Wdh+S4jeWPr+i+vu+8jOivt+ajgOafpee9kee7nOWQjumHjeivleOAgiJ9JwogICAgICAgIHJldHVybgogICAgZmkKCiAgICBjdXJyZW50PSQoZ2V0X2N1cnJlbnRfdmVyc2lvbikKCiAgICBpZiAhIHZlcnNpb25fbmV3ZXIgIiRMQVRFU1QiICIkY3VycmVudCI7IHRoZW4KICAgICAgICBvdXRwdXRfanNvbiAie1wic3VjY2Vzc1wiOmZhbHNlLFwibWVzc2FnZVwiOlwi5b2T5YmN54mI5pysICR7Y3VycmVudDot5pyq55+lfSDlt7LmmK/mnIDmlrDniYjmnKzvvIgke0xBVEVTVH3vvInvvIzml6DpnIDljYfnuqfjgIJcIn0iCiAgICAgICAgcmV0dXJuCiAgICBmaQoKICAgIGJ1aWxkX3N0YWdlcyAiJGN1cnJlbnQiCiAgICB0b3RhbD0keyNTX1RBR1tAXX0KCiAgICBsb2cgInVwZ3JhZGUgc3RhcnQ6IGN1cnJlbnQ9JGN1cnJlbnQgdGFyZ2V0PSRMQVRFU1Qgc3RhZ2VzPSR0b3RhbCBzb3VyY2U9JFJFTF9TT1VSQ0UiCgogICAgd29yaz0kKG1rdGVtcCAtZCAiJHtWQVJfRElSfS91cGdyYWRlLlhYWFhYWCIgMj4vZGV2L251bGwpCiAgICBpZiBbIC16ICIkd29yayIgXSB8fCBbICEgLWQgIiR3b3JrIiBdOyB0aGVuCiAgICAgICAgd29yaz0kKG1rdGVtcCAtZCAvdG1wL2ZuLW1lbW9zLXVwZ3JhZGUuWFhYWFhYIDI+L2Rldi9udWxsKQogICAgZmkKICAgIGlmIFsgLXogIiR3b3JrIiBdIHx8IFsgISAtZCAiJHdvcmsiIF07IHRoZW4KICAgICAgICBvdXRwdXRfanNvbiAneyJzdWNjZXNzIjpmYWxzZSwibWVzc2FnZSI6IuaXoOazleWIm+W7uuS4tOaXtuebruW9le+8jOWNh+e6p+WPlua2iOOAgiJ9JwogICAgICAgIHJldHVybgogICAgZmkKICAgIFdPUktfRElSPSIkd29yayIKICAgIHRyYXAgY2xlYW51cF93b3JrIEVYSVQKCiAgICAjIOWFiOaKiuaJgOaciemYtuauteS4i+i9veW5tuagoemqjOWujO+8jOWGjeWBnOacjeWKoe+8jOmBv+WFjeWBnOacjeWQjuaJjeWPkeeOsOS4i+i9veWksei0pQogICAgZm9yIGkgaW4gJChzZXEgMCAkKCh0b3RhbCAtIDEpKSk7IGRvCiAgICAgICAgZGlyPSIke3dvcmt9L3Mke2l9IgogICAgICAgIG1rZGlyIC1wICIkZGlyIiAyPi9kZXYvbnVsbAogICAgICAgIGlmICEgZG93bmxvYWRfYXNzZXQgIiR7U19UQUdbJGldfSIgIiR7U19WRVJbJGldfSIgIiR7U19BU1NFVFskaV19IiAiJGRpciI7IHRoZW4KICAgICAgICAgICAgb3V0cHV0X2pzb24gIntcInN1Y2Nlc3NcIjpmYWxzZSxcIm1lc3NhZ2VcIjpcIuS4i+i9vSAke1NfVkVSWyRpXX0g5aSx6LSl77ya5omA5pyJ5LiL6L295rqQ5Z2H5LiN5Y+v55So77yM5b2T5YmN54mI5pys5L+d5oyB5LiN5Y+Y44CCXCJ9IgogICAgICAgICAgICByZXR1cm4KICAgICAgICBmaQogICAgICAgIGlmICEgcHJlcGFyZV9zdGFnZSAiJHtTX1ZFUlskaV19IiAiJGRpciI7IHRoZW4KICAgICAgICAgICAgb3V0cHV0X2pzb24gIntcInN1Y2Nlc3NcIjpmYWxzZSxcIm1lc3NhZ2VcIjpcIiR7U19WRVJbJGldfSDnmoTkuozov5vliLbml6DmlYjmiJbniYjmnKzkuI3nrKbvvIzljYfnuqflt7Llj5bmtojvvIzlvZPliY3niYjmnKzkv53mjIHkuI3lj5jjgIJcIn0iCiAgICAgICAgICAgIHJldHVybgogICAgICAgIGZpCiAgICAgICAgU19CSU5bJGldPSIke2Rpcn0veC9tZW1vcyIKICAgICAgICBTX0RJUlskaV09IiRkaXIiCiAgICBkb25lCgogICAgb3JpZ19iYWNrdXA9IiR7QkFDS1VQX1JPT1R9LyQoZGF0ZSArJVklbSVkLSVIJU0lUykiCgogICAgZm9yIGkgaW4gJChzZXEgMCAkKCh0b3RhbCAtIDEpKSk7IGRvCiAgICAgICAgc3RhZ2Vfb2s9Im5vIgogICAgICAgIHByZXZfYmluPSIke1NfRElSWyRpXX0vcHJldi1tZW1vcyIKCiAgICAgICAgaWYgISBzdG9wX2FwcDsgdGhlbgogICAgICAgICAgICAjIOerr+WPo+ayoemHiuaUvu+8jOe7neS4jeiDvee7p+e7reabv+aNou+8jOebtOaOpeaUvuW8gwogICAgICAgICAgICBzdGFydF9hcHAKICAgICAgICAgICAgd2FpdF9oZWFsdGh5CiAgICAgICAgICAgIG91dHB1dF9qc29uICd7InN1Y2Nlc3MiOmZhbHNlLCJtZXNzYWdlIjoi5peg5rOV5YGc5q2i5pen54mIIE1lbW9z77yI56uv5Y+j5LuN6KKr5Y2g55So77yJ77yM5Y2H57qn5bey5Y+W5raI44CCIn0nCiAgICAgICAgICAgIHJldHVybgogICAgICAgIGZpCgogICAgICAgIGlmIFsgIiRpIiA9ICIwIiBdOyB0aGVuCiAgICAgICAgICAgIGJhY2t1cF9vcmlnaW5hbCAiJG9yaWdfYmFja3VwIgogICAgICAgICAgICBsb2cgIm9yaWdpbmFsIGJhY2t1cDogJG9yaWdfYmFja3VwIgogICAgICAgIGZpCgogICAgICAgIFsgLWYgIiRNRU1PU19CSU4iIF0gJiYgY3AgLWEgIiRNRU1PU19CSU4iICIkcHJldl9iaW4iIDI+L2Rldi9udWxsCgogICAgICAgIGlmICEgaW5zdGFsbF9iaW5hcnkgIiR7U19CSU5bJGldfSI7IHRoZW4KICAgICAgICAgICAgbG9nICJpbnN0YWxsIGZhaWxlZCBmb3IgJHtTX1ZFUlskaV19IgogICAgICAgICAgICBbIC1mICIkcHJldl9iaW4iIF0gJiYgaW5zdGFsbF9iaW5hcnkgIiRwcmV2X2JpbiIKICAgICAgICAgICAgc3RhcnRfYXBwCiAgICAgICAgICAgIHdhaXRfaGVhbHRoeQogICAgICAgICAgICBvdXRwdXRfanNvbiAie1wic3VjY2Vzc1wiOmZhbHNlLFwibWVzc2FnZVwiOlwi5pu/5o2iICR7U19WRVJbJGldfSDkuozov5vliLblpLHotKXvvIzlt7LmgaLlpI3ljp/niYjmnKzov5DooYzjgIJcIn0iCiAgICAgICAgICAgIHJldHVybgogICAgICAgIGZpCgogICAgICAgIHN0YXJ0X2FwcAoKICAgICAgICBpZiB3YWl0X2hlYWx0aHk7IHRoZW4KICAgICAgICAgICAgbG9nICJzdGFnZSAkKChpICsgMSkpLyR0b3RhbCBvazogJHtTX1ZFUlskaV19IgogICAgICAgICAgICBjb250aW51ZQogICAgICAgIGZpCgogICAgICAgICMg6K+l6Zi25q615aSx6LSl77ya5YWI5Zue5rua5Yiw5LiK5LiA54mI5pysCiAgICAgICAgbG9nICJzdGFnZSAkKChpICsgMSkpLyR0b3RhbCBmYWlsZWQgKCR7U19WRVJbJGldfSksIHJvbGxpbmcgYmFjayIKICAgICAgICBzdG9wX2FwcAogICAgICAgIFsgLWYgIiRwcmV2X2JpbiIgXSAmJiBpbnN0YWxsX2JpbmFyeSAiJHByZXZfYmluIgogICAgICAgIHN0YXJ0X2FwcAoKICAgICAgICBpZiB3YWl0X2hlYWx0aHk7IHRoZW4KICAgICAgICAgICAgaWYgWyAiJGkiID0gIjAiIF07IHRoZW4KICAgICAgICAgICAgICAgIG91dHB1dF9qc29uICJ7XCJzdWNjZXNzXCI6ZmFsc2UsXCJtZXNzYWdlXCI6XCLljYfnuqfliLAgJHtTX1ZFUlskaV19IOWksei0pe+8jOW3suiHquWKqOWbnua7muWIsCAke2N1cnJlbnQ6LeWOn+eJiOacrH3jgIJcIn0iCiAgICAgICAgICAgIGVsc2UKICAgICAgICAgICAgICAgIG91dHB1dF9qc29uICJ7XCJzdWNjZXNzXCI6ZmFsc2UsXCJtZXNzYWdlXCI6XCLljYfnuqfliLAgJHtTX1ZFUlskaV19IOWksei0pe+8jOW3suWbnua7muWIsCAke1NfVkVSWyQoKGkgLSAxKSldfe+8iOWPr+ato+W4uOS9v+eUqO+8jOWPr+eojeWQjumHjeivle+8ieOAglwifSIKICAgICAgICAgICAgZmkKICAgICAgICAgICAgcmV0dXJuCiAgICAgICAgZmkKCiAgICAgICAgIyDlm57mu5rlkI7ku43otbfkuI3mnaXvvJrmgaLlpI3ljp/lp4vkuozov5vliLYgKyDmlbDmja4KICAgICAgICBsb2cgInJvbGxiYWNrIGZhaWxlZCwgcmVzdG9yaW5nIG9yaWdpbmFsIGJhY2t1cCIKICAgICAgICBpZiByZXN0b3JlX29yaWdpbmFsICIkb3JpZ19iYWNrdXAiOyB0aGVuCiAgICAgICAgICAgIG91dHB1dF9qc29uICJ7XCJzdWNjZXNzXCI6ZmFsc2UsXCJtZXNzYWdlXCI6XCLljYfnuqflpLHotKXvvIzlt7LmgaLlpI3ljp/lp4vniYjmnKzkuI7mlbDmja7vvIgke2N1cnJlbnQ6LeWkh+S7veeJiOacrH3vvInjgIJcIn0iCiAgICAgICAgZWxzZQogICAgICAgICAgICBvdXRwdXRfanNvbiAneyJzdWNjZXNzIjpmYWxzZSwibWVzc2FnZSI6IuWNh+e6p+Wksei0peS4lOaBouWkjeWOn+Wni+eJiOacrOacquaIkOWKn++8jOivt+afpeeciyBpbmZvLmxvZ++8jOWkh+S7veS9jeS6jiAvdmFyL2FwcHMvZm4tbWVtb3MvdmFyL2JhY2t1cOOAgiJ9JwogICAgICAgIGZpCiAgICAgICAgcmV0dXJuCiAgICBkb25lCgogICAgY3VycmVudD0kKGdldF9jdXJyZW50X3ZlcnNpb24pCiAgICBsb2cgInVwZ3JhZGUgY29tcGxldGU6IG5vdyAkY3VycmVudCIKICAgIG91dHB1dF9qc29uICJ7XCJzdWNjZXNzXCI6dHJ1ZSxcIm1lc3NhZ2VcIjpcIk1lbW9zIOW3suWNh+e6p+iHsyAke2N1cnJlbnR977yM5pyN5Yqh5bey6YeN5ZCv5bm26YCa6L+H5YGl5bq35qOA5p+l44CCXCJ9Igp9CgpyZXN0YXJ0X2FwcCgpIHsKICAgIGxvY2FsIGN1cnJlbnQKICAgIGN1cnJlbnQ9JChnZXRfY3VycmVudF92ZXJzaW9uKQogICAgbG9nICJyZXN0YXJ0X2FwcCBjYWxsZWQgKGN1cnJlbnQ9JGN1cnJlbnQpIgoKICAgIGlmICEgc3RvcF9hcHA7IHRoZW4KICAgICAgICBvdXRwdXRfanNvbiAneyJzdWNjZXNzIjpmYWxzZSwibWVzc2FnZSI6IuaXoOazleWBnOatoiBNZW1vc++8iOerr+WPo+S7jeiiq+WNoOeUqO+8ie+8jOivt+ajgOafpei/m+eoi+OAgiJ9JwogICAgICAgIHJldHVybgogICAgZmkKCiAgICBzdGFydF9hcHAKCiAgICBpZiB3YWl0X2hlYWx0aHk7IHRoZW4KICAgICAgICBvdXRwdXRfanNvbiAie1wic3VjY2Vzc1wiOnRydWUsXCJtZXNzYWdlXCI6XCJNZW1vcyDmnI3liqHlt7Lph43lkK/vvIjniYjmnKwgJHtjdXJyZW50Oi3mnKrnn6V977yJ44CCXCJ9IgogICAgZWxzZQogICAgICAgIG91dHB1dF9qc29uICd7InN1Y2Nlc3MiOmZhbHNlLCJtZXNzYWdlIjoiTWVtb3Mg6YeN5ZCv5aSx6LSl77yM6K+35p+l55yLIGluZm8ubG9n44CCIn0nCiAgICBmaQp9CgojIC0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLQojIOWFpeWPowojIC0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLS0tLQoKUkVRVUVTVF9NRVRIT0Q9IiR7UkVRVUVTVF9NRVRIT0Q6LUdFVH0iCkFDVElPTj0iIgoKaWYgWyAiJFJFUVVFU1RfTUVUSE9EIiA9ICJQT1NUIiBdOyB0aGVuCiAgICBDT05URU5UX0xFTj0iJHtDT05URU5UX0xFTkdUSDotMH0iCiAgICBpZiBbICIkQ09OVEVOVF9MRU4iIC1ndCAwIF0gMj4vZGV2L251bGw7IHRoZW4KICAgICAgICBQT1NUX0RBVEE9JChkZCBicz0xIGNvdW50PSRDT05URU5UX0xFTiAyPi9kZXYvbnVsbCkKICAgICAgICBBQ1RJT049JChlY2hvICIkUE9TVF9EQVRBIiB8IHNlZCAtbiAncy8uKmFjdGlvbj1cKFteJl0qXCkuKi9cMS9wJykKICAgIGZpCmZpCgppZiBbIC16ICIkQUNUSU9OIiBdOyB0aGVuCiAgICBBQ1RJT049JChlY2hvICIke1FVRVJZX1NUUklOR30iIHwgc2VkIC1uICdzLy4qYWN0aW9uPVwoW14mXSpcKS4qL1wxL3AnKQpmaQoKbG9nICJyZXF1ZXN0OiBtZXRob2Q9JFJFUVVFU1RfTUVUSE9EIGFjdGlvbj0kQUNUSU9OIgoKY2FzZSAiJEFDVElPTiIgaW4KICAgIGNoZWNrKQogICAgICAgIGNoZWNrX3VwZGF0ZQogICAgICAgIDs7CiAgICB1cGdyYWRlKQogICAgICAgIGRvX3VwZ3JhZGUKICAgICAgICA7OwogICAgcmVzdGFydCkKICAgICAgICByZXN0YXJ0X2FwcAogICAgICAgIDs7CiAgICAqKQogICAgICAgIG91dHB1dF9qc29uICd7ImVycm9yIjoidW5rbm93biBhY3Rpb24ifScKICAgICAgICA7Owplc2FjCgpleGl0IDAK"

APP_LINK="/var/apps/fn-memos"
MODE="install"

# ---- 颜色 ---------------------------------------------------
if [ -t 1 ]; then
    C_RESET=$'\033[0m'
    C_RED=$'\033[31m'
    C_GREEN=$'\033[32m'
    C_YELLOW=$'\033[33m'
    C_BLUE=$'\033[36m'
    C_BOLD=$'\033[1m'
else
    C_RESET=""; C_RED=""; C_GREEN=""; C_YELLOW=""; C_BLUE=""; C_BOLD=""
fi

say()  { printf '%s[*]%s %s\n'   "$C_BLUE"   "$C_RESET" "$*"; }
ok()   { printf '  %s[OK]%s   %s\n' "$C_GREEN" "$C_RESET" "$*"; }
warn() { printf '  %s[WARN]%s %s\n' "$C_YELLOW" "$C_RESET" "$*"; }
die()  { printf '  %s[FAIL]%s %s\n' "$C_RED" "$C_RESET" "$*" >&2; exit 1; }

pause() {
    printf '\n'
    read -rp "按回车键继续..." _ || true
}

confirm() {
    local prompt="$1" default="${2:-N}" ans
    read -rp "$prompt [${default}]: " ans || return 1
    ans="${ans:-$default}"
    [[ "$ans" =~ ^[Yy] ]]
}

# ---- 参数 ---------------------------------------------------
if [ "$#" -eq 0 ]; then
    if [ -t 0 ]; then
        MODE="menu"
    else
        MODE="install"
    fi
else
    for a in "$@"; do
        case "$a" in
            --check)    MODE="check" ;;
            --upgrade)  MODE="upgrade" ;;
            --rollback) MODE="rollback" ;;
            --install)  MODE="install" ;;
            --menu)     MODE="menu" ;;
            -h|--help)  MODE="help" ;;
            *) echo "未知参数：$a（可用 --check / --upgrade / --rollback / --install / --menu / --help）" >&2; exit 2 ;;
        esac
    done
fi

# ---- root 检查（菜单和改文件的动作需要 root） ----------------
case "$MODE" in
    menu|install|upgrade|rollback)
        if [ "$(id -u)" != "0" ]; then
            if [ -t 0 ] && command -v sudo >/dev/null 2>&1; then
                exec sudo -E bash "$0" "$@"
            fi
            echo "需要 root 权限，请执行: sudo bash $0" >&2
            exit 1
        fi
        ;;
esac

# ---- 基础函数 -----------------------------------------------
init_app() {
    [ -e "$APP_LINK/target" ] || { die "未找到 $APP_LINK/target，请先在应用中心安装 Memos（fn-memos）。"; return 1; }
    APP="$(readlink -f "$APP_LINK/target")"
    UI="$APP/ui"
    BIN="$APP/bin/memos"
    VAR="$(readlink -f "$APP_LINK/var" 2>/dev/null || echo "$APP_LINK/var")"
    CGI="$UI/api.cgi"
    [ -d "$UI" ] || { die "$UI 不存在，应用结构异常。"; return 1; }
    return 0
}

cur_md5()   { if [ -f "$1" ]; then md5sum "$1" 2>/dev/null | awk '{print $1}'; fi; }
bin_ver()   { if [ -x "$BIN" ]; then "$BIN" --version 2>/dev/null | head -n1; else echo "未知"; fi; }
run_check() { REQUEST_METHOD=POST QUERY_STRING=action=check bash "$CGI" 2>/dev/null | tail -n1; }

refresh_state() {
    INSTALLED_MD5="$(cur_md5 "$CGI")"
    IS_PATCHED="no"
    [ "$INSTALLED_MD5" = "$PATCHED_MD5" ] && IS_PATCHED="yes"
}

show_state() {
    say "当前状态"
    echo "  应用目录   : $APP"
    echo "  二进制版本 : $(bin_ver)"
    if [ -n "$INSTALLED_MD5" ]; then
        echo "  管理脚本   : ${INSTALLED_MD5:0:12}... ($(stat -c %s "$CGI" 2>/dev/null) 字节)"
    else
        echo "  管理脚本   : 缺失"
    fi
    echo "  修复补丁   : $([ "$IS_PATCHED" = "yes" ] && echo "已安装" || echo "未安装")"
    echo "  版本检测   : $(run_check)"
}

# ---- 菜单动作 -----------------------------------------------
do_check() {
    init_app
    refresh_state
    echo "== fix-memos-upgrade v$VERSION =="
    show_state
    echo
    echo "  日志：$VAR/upgrade.log"
    echo "  信息：$VAR/info.log"
}

do_install() {
    init_app
    refresh_state
    echo "== fix-memos-upgrade v$VERSION =="
    say "应用目录：$APP"

    if [ "$IS_PATCHED" = "yes" ]; then
        ok "修复版 api.cgi 已在位（$PATCHED_MD5），跳过安装"
    else
        TMP="$(mktemp 2>/dev/null)" || die "无法创建临时文件"
        printf '%s' "$API_CGI_B64" | base64 -d > "$TMP" 2>/dev/null || { rm -f "$TMP"; die "内置补丁解码失败"; }
        GOT="$(cur_md5 "$TMP")"
        if [ "$GOT" != "$PATCHED_MD5" ]; then
            rm -f "$TMP"
            die "内置补丁校验失败（得到 ${GOT:-空}），已中止，未改动任何文件"
        fi
        ok "内置补丁校验通过（$GOT）"

        TS="$(date +%Y%m%d-%H%M%S)"
        if [ -f "$CGI" ]; then
            cp -a "$CGI" "$UI/api.cgi.orig-$TS" || { rm -f "$TMP"; die "备份原脚本失败"; }
            ok "已备份原脚本：$UI/api.cgi.orig-$TS"
        fi

        install -m 0755 "$TMP" "$CGI" || { rm -f "$TMP"; die "写入 $CGI 失败（应用目录只读？）"; }
        rm -f "$TMP"
        id fn-memos >/dev/null 2>&1 && chown fn-memos:fn-memos "$CGI"

        if ! bash -n "$CGI"; then
            if [ -f "$UI/api.cgi.orig-$TS" ]; then
                install -m 0755 "$UI/api.cgi.orig-$TS" "$CGI"
                die "语法检查失败，已回滚到原脚本"
            fi
            die "语法检查失败，且无备份可回滚"
        fi
        ok "已安装修复版 api.cgi（$(stat -c %s "$CGI") 字节，语法检查通过）"
        INSTALLED_MD5="$PATCHED_MD5"
        IS_PATCHED="yes"
    fi

    say "版本检测自测"
    RES="$(run_check)"
    echo "  $RES"
    case "$RES" in
        *'"latest_version":""'*)
            warn "仍取不到最新版本：检查本机到 api.github.com / ghfast.top 的网络"
            ;;
        *)
            ok "检测链路正常"
            ;;
    esac

    echo
    show_state
    echo
    say "日志：$VAR/upgrade.log 与 $VAR/info.log"
    say "升级备份：$VAR/backup/<时间戳>/"
    echo "  之后在「Memos 管理」页面点“检查更新 / 升级 Memos”即可；"
    echo "  应用中心重装或升级 fn-memos 后再跑一次本脚本即可恢复。"
}

do_upgrade() {
    if [ -t 0 ]; then
        echo "升级会停服 1-2 分钟，并自动备份二进制和 data/。"
        confirm "确认现在升级 Memos?" Y || { say "已取消"; return 0; }
    fi

    do_install

    echo
    say "执行升级（自动备份；失败自动回滚）"
    REQUEST_METHOD=POST QUERY_STRING=action=upgrade bash "$CGI"
    echo

    refresh_state
    show_state
}

do_rollback() {
    init_app
    refresh_state
    echo "== fix-memos-upgrade v$VERSION =="
    say "应用目录：$APP"

    NEWEST="$(ls -1t "$UI"/api.cgi.orig-* 2>/dev/null | head -n1)"
    [ -n "$NEWEST" ] || die "没找到 api.cgi.orig-* 备份，无法回滚。"

    if [ -t 0 ]; then
        if ! confirm "确认回滚到 $(basename "$NEWEST") ?" N; then
            say "已取消"
            return 0
        fi
    fi

    TS="$(date +%Y%m%d-%H%M%S)"
    cp -a "$CGI" "$UI/api.cgi.patched-$TS" 2>/dev/null && ok "已保存当前的修复版为 api.cgi.patched-$TS"
    install -m 0755 "$NEWEST" "$CGI" || die "恢复失败"
    id fn-memos >/dev/null 2>&1 && chown fn-memos:fn-memos "$CGI"
    ok "已回滚到 $NEWEST"

    refresh_state
    show_state
}

show_logs() {
    init_app
    echo "== 最近日志 =="
    local f
    for f in "$VAR/upgrade.log" "$VAR/info.log"; do
        echo
        echo "----- $f -----"
        if [ -f "$f" ]; then
            tail -n 60 "$f"
        else
            warn "文件不存在：$f"
        fi
    done
}

show_help() {
    cat <<EOF
=============================================================================
 Memos 升级修复  v$VERSION
=============================================================================

作用:
  修复飞牛 fn-memos 的「Memos 管理」检测不到更新、升级失败的问题。
  修复版 api.cgi 会走 api.github.com + 镜像、兼容有/无 v 前缀的版本号、
  自动插入 0.31.0 过渡版本、下载校验 SHA256、升级失败自动回滚。

菜单:
  1) 安装/修复补丁   装修复版 api.cgi 到 $APP_LINK/target/ui/ 并自检
  2) 检查状态       只读查看二进制版本、补丁状态、版本检测结果
  3) 升级 Memos     先确保补丁在位，再执行一次升级（会停服，约 1-2 分钟）
  4) 回滚 api.cgi   恢复最近一次 api.cgi.orig-* 备份
  5) 查看日志       upgrade.log / info.log 最后 60 行
  6) 使用说明       本页

命令行:
  sudo bash fix-memos-upgrade.sh             安装/修复补丁
  sudo bash fix-memos-upgrade.sh --check     只读体检
  sudo bash fix-memos-upgrade.sh --upgrade   修复并升级
  sudo bash fix-memos-upgrade.sh --rollback  回滚 api.cgi
  sudo bash fix-memos-upgrade.sh --menu      强制进入菜单

注意:
  - 应用中心重装/升级 fn-memos 会覆盖 api.cgi，重跑菜单 1 即可恢复。
  - 升级前会自动备份二进制和 data/ 到 $APP_LINK/var/backup/<时间戳>/。
  - 本脚本只处理「检测更新 / 升级 Memos」，附件目录权限是另一件事。
  - 升级前建议确认 /vol2 至少有几 GB 空闲。
=============================================================================
EOF
}

# ---- 菜单 ---------------------------------------------------
menu() {
    local c
    while :; do
        clear 2>/dev/null || true
        printf '%s\n' "============================================================"
        printf '  Memos 升级修复  v%s\n' "$VERSION"
        printf '  应用: %s\n' "$APP_LINK"
        printf '%s\n' "============================================================"
        printf '  1) 安装/修复补丁（装 api.cgi + 自检）\n'
        printf '  2) 检查状态（版本 / 补丁 / 检测结果）\n'
        printf '  3) 升级 Memos 到最新版\n'
        printf '  4) 回滚 api.cgi 到原版\n'
        printf '  5) 查看日志\n'
        printf '  6) 使用说明\n'
        printf '  0) 退出\n'
        printf '%s\n' "------------------------------------------------------------"
        read -rp "请选择 [0-6]: " c || exit 0
        case "$c" in
            1) ( do_install ); pause ;;
            2) ( do_check ); pause ;;
            3) ( do_upgrade ); pause ;;
            4) ( do_rollback ); pause ;;
            5) ( show_logs ); pause ;;
            6) show_help; pause ;;
            0|q|Q) exit 0 ;;
            *) warn "无效选择"; sleep 1 ;;
        esac
    done
}

# ---- 入口 ---------------------------------------------------
case "$MODE" in
    menu)     menu ;;
    check)    do_check ;;
    install)  do_install ;;
    upgrade)  do_upgrade ;;
    rollback) do_rollback ;;
    help)     show_help ;;
esac
