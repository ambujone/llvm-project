; RUN: llc < %s -mtriple=arm64-apple-ios | FileCheck %s

; Can't fold the increment by 1<<12 into a post-increment load
; rdar://10301335

@test_data = common global i32 0, align 4

define void @t() nounwind ssp {
; CHECK-LABEL: t:
entry:
  br label %for.body

for.body:
; CHECK: for.body
; CHECK: ldr w{{[0-9]+}}, [x[[REG:[0-9]+]]]
; CHECK: add x[[REG]], x[[REG]], #1, lsl  #12
  %addr = phi ptr [ inttoptr (i64 34628173824 to ptr), %entry ], [ %addr.next, %for.body ]
  %0 = load i32, ptr %addr, align 4096
  store volatile i32 %0, ptr @test_data, align 4
  %addr.next = getelementptr i8, ptr %addr, i64 4096
  %exitcond = icmp eq i32 %0, 0
  br i1 %exitcond, label %for.end, label %for.body

for.end:
  ret void
}
