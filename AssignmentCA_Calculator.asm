.data
	instructionInput: .asciiz "Please insert your expression: "
	fileName: .asciiz "calc_log.txt"
	expression: .space 100
	quit: .asciiz "quit"
	validSymbol: .asciiz "0123456789+-*/.M^!()"
	invalidSymbol: .asciiz "You inserted an invalid character in your expression.\n"
	tempNum: .space 32
	ten: .double 10
	zero: .double 0
	one: .double 1
	two: .double 2
	three: .double 3
	four: .double 4
	five: .double 5
	six: .double 6
	seven: .double 7
	eight: .double 8
	nine: .double 9
	floating_point: .double 0.1
	stackOperation: .space 256
	output: .space 256
	stackOutput: .space 256
	postfix: .space 100
	null: .asciiz "\0"
	M_number: .asciiz "M"
	space: .asciiz " "
	newline: .asciiz "\n"
	DEBUG:	.asciiz "DEBUG\n"
	size: .word 0
	unary_minus: .asciiz "~"
	unary_plus: .asciiz "&"
	minus: .double -1
	Result: .asciiz "Result: "
	length: .word 0
	dot: .asciiz "."
	string_converted: .space 256
	sizeNumber: .word 1
	minus_sign: .asciiz "-"
	max: .double 2147483647
	min: .double -2147483648
	out_of_range: .asciiz "The result is out of range of number that calculator can support. Please enter another expression\n"
	zero_string: .asciiz "0"
.text
main:
	
	#OPEN THE FILE
	li $v0, 13       
	la $a0, fileName 
	li $a1, 1        
	li $a2, 0        
	syscall          
	move $s0, $v0    
	
	l.d $f10, zero
	loop:
	#WRITE THE INFORMATION INTO THE FILE
	li $v0, 4
	la $a0, instructionInput
	syscall
	
	li $v0, 15       
	move $a0, $s0    
	la $a1, instructionInput     
	li $a2, 31   
	syscall          
	
	li $v0, 8
	la $a0, expression
	li $a1, 100
	syscall
	
	li $v0, 15
	move $a0, $s0
	la $a1, expression
	li $a2, 100
	syscall
	
	la $a0, expression
	la $a1, quit
	
	lb $t3, ($a0)
	lb $t4, ($a1)
	bne $t3, $t4, checkNumber_andParathesis
	
	lb $t3, 1($a0)
	lb $t4, 1($a1)
	bne $t3, $t4, checkNumber_andParathesis
	
	lb $t3, 2($a0)
	lb $t4, 2($a1)
	bne $t3, $t4, checkNumber_andParathesis
	
	lb $t3, 3($a0)
	lb $t4, 3($a1)
	bne $t3, $t4, checkNumber_andParathesis
	j exit
	
	
	###
	##	$t0 address of expression
	## 	$t1 address of validSymbol
	##	$f10 value of M
		checkNumber_andParathesis:
		la $t0, expression
		la $t1, validSymbol
		
		lb $t3, ($t0)
			loop_checkNumber_andParathesis:
				lb $t3, ($t0)
				beq $t3, '0', check_num_pa
				beq $t3, '1', check_num_pa
				beq $t3, '2', check_num_pa
				beq $t3, '3', check_num_pa
				beq $t3, '4', check_num_pa
				beq $t3, '5', check_num_pa
				beq $t3, '6', check_num_pa
				beq $t3, '7', check_num_pa
				beq $t3, '8', check_num_pa
				beq $t3, '9', check_num_pa
				
				beq $t3, '\n', checkValid
				addi $t0, $t0, 1
				j loop_checkNumber_andParathesis
			check_num_pa:
				addi $t0, $t0, 1
				lb $t3, ($t0)
				beq $t3, '\n', checkValid
				beq $t3, '(', Invalid
				j loop_checkNumber_andParathesis
		checkValid:
			la $t0, expression
			la $t1, validSymbol
			
			###
			##	$t2 byte of expression
			##	$t3 byte of validSymbol
			##	$t4 number of 20
			
			loopOfExpression:
				lb $t2, ($t0)
				beq $t2, '\n', checkParentheses
				li $t4, 20
				loopOfValidSymbol:
					beqz $t4, Invalid
					lb $t3, ($t1)
					
					beq $t2, 'M', checkNumberNearBefore
					checkContinue:
					beq $t2, '.', checkDot
					checkSecondTime:
						beq $t3, $t2, resetExpression
						addi $t1, $t1, 1
						subi $t4, $t4, 1
						j loopOfValidSymbol
				
				checkNumberNearBefore:
					beq $t0, 0, checkNumberNearAfter
					subi $t0, $t0, 1
					###
					#	$t5 number of 10
					#	$t6 load byte of t0
					#	$t7 load address of validSymbol => $t8 load byte
					li $t5, 10
					lb $t6, ($t0)
					la $t7, validSymbol
					lb $t8, ($t7)
						loopcheckNumberNearBefore:
							beqz $t5, checkNumberNearAfter
							subi $t5, $t5, 1
							beq $t6, $t8, Invalid
							addi $t7, $t7, 1
							lb $t8, ($t7)
							j loopcheckNumberNearBefore
	
					checkNumberNearAfter:
						addi $t0, $t0, 2
						lb $t5, ($t0)
						beq $t5, '\n', resetBeforecheckM
						
						li $t5, 10
						lb $t6, ($t0)
						la $t7, validSymbol
						lb $t8, ($t7)
						
						loopcheckNumberNearAfter:
							beqz $t5, resetBeforecheckM
							subi $t5, $t5, 1
							beq $t6, $t8, Invalid
							addi $t7, $t7, 1
							lb $t8, ($t7)
							j loopcheckNumberNearAfter
						
						resetBeforecheckM:
							subi $t0, $t0, 1
							j checkM
						
				checkM:	
					addi $t0, $t0, 1
					lb $t2, ($t0)
					beq $t2, '.', Invalid
					subi $t0, $t0, 1
					lb $t2, ($t0)
					j checkContinue
				checkDot:
					#li $v0, 4
					#la $a0, DEBUG
					#move $a0, $a0
					#syscall
				
					beqz $t0, Invalid
					subi $t0, $t0, 1
					
						###
						##	$t5 number of 10
						## 	$t6 temp of expression => t8
						##	$t7 temp of validSymbol => t9
					li $t5, 10
					la $t6, ($t0)
					la $t7, validSymbol
					loopCheckDotBefore:
					
						beqz $t5, Invalid
						subi $t5, $t5, 1
						lb $t8, ($t6)
						lb $t9, ($t7)
						
						beq $t8, $t9, loopCheckDotAfter
						addi $t7, $t7, 1
						j loopCheckDotBefore
					loopCheckDotAfter:
						addi $t0, $t0, 2
						la $t6, ($t0)
						lb $t8, ($t6)
						beq $t8, 'M', Invalid
						beq $t8, '\n', Invalid
						j check_whether_number
						continue_loopCheckDotAfter:
						subi $t0, $t0, 1
						j checkSecondTime
					check_whether_number:
						beq $t8, '0', continue_loopCheckDotAfter
						beq $t8, '1', continue_loopCheckDotAfter
						beq $t8, '2', continue_loopCheckDotAfter
						beq $t8, '3', continue_loopCheckDotAfter
						beq $t8, '4', continue_loopCheckDotAfter
						beq $t8, '5', continue_loopCheckDotAfter
						beq $t8, '6', continue_loopCheckDotAfter
						beq $t8, '7', continue_loopCheckDotAfter
						beq $t8, '8', continue_loopCheckDotAfter
						beq $t8, '9', continue_loopCheckDotAfter
						
						j Invalid
								
			
				resetExpression:
					addi $t0, $t0, 1
					la $t1, validSymbol
					j loopOfExpression
					
				checkParentheses:
					la $t0, expression
					lb $t3, ($t0)
					li $t4, 0
					li $t5, 0
					###
					## 	t3 load byte of expression
					##	t4 number of openBracket
					##	t5 number of closeBracket
					
						loopcheckParentheses:
							beq $t3, '\n', checkEqualParentheses
							beq $t3, '(', addOpenBracket
							beq $t3, ')', addCloseBracket
							addi $t0, $t0, 1
							lb $t3, ($t0)
							j loopcheckParentheses
							addOpenBracket:
								addi $t4, $t4, 1
								addi $t0, $t0, 1
								lb $t3, ($t0)
								j loopcheckParentheses
							addCloseBracket:
								addi $t5, $t5, 1
								addi $t0, $t0, 1
								lb $t3, ($t0)
								j loopcheckParentheses
						checkEqualParentheses:
							beq $t4, $t5, change_unary
							j Invalid
				Invalid:
					la $a0, invalidSymbol
					li $v0, 4
					syscall
					
					li $v0, 15
					move $a0, $s0
					la $a1, invalidSymbol
					li $a2, 52
					syscall
					
					li $v0, 15
					move $a0, $s0
					la $a1, newline
					li $a2, 1
					syscall
					
					j reset_all
					j loop
					
				change_unary:
					la $t0, expression
					lb $t2, ($t0)
					
					beq $t2, '-', change_minus
					beq $t2, '+', change_plus
					beqz $t2, exit
					addi $t0, $t0, 1
					continue_chane_unary:
						lb $t2, ($t0)
						
						loop_continue_chane_unary:
							lb $t2, ($t0)
							beqz $t2, print_new_expression
							beq $t2, '-', check_unary_minus
							beq $t2, '+', check_unary_plus
							continue_loop:
							addi $t0, $t0, 1
							
							j loop_continue_chane_unary
							
							
				check_unary_minus:
					subi $t0, $t0, 1
					lb $t2, ($t0)
					
					beq $t2, '(', operate_change_minus
					addi $t0, $t0, 1
					j continue_loop
				check_unary_plus:
					subi $t0, $t0, 1
					lb $t2, ($t0)
					
					beq $t2, '(', operate_change_plus
					addi $t0, $t0, 1
					j continue_loop
				operate_change_minus:
					addi $t0, $t0, 1
					j change_minus
				operate_change_plus:
					addi $t0, $t0, 1
					j change_plus
					
					
				change_minus:
					la $t3, unary_minus
					lb $t3, ($t3)
					sb $t3, ($t0)
					
					
					j continue_loop
				change_plus:
					la $t3, unary_plus
					lb $t3, ($t3)
					sb $t3, ($t0)
					addi $t0, $t0, 1
					
					j continue_loop
					
				print_new_expression:
					la $t0, expression
					
					#li $v0, 4
					#move $a0, $t0
					#syscall
					
					
			#####################################################################
			
			##	CHANGE INFIX TO POSTFIX
				###	t0 is expression
				###	a1 is output
				###	a2 is stackOperation
				### 	a3 the temporary of tempNum
				
				###	t3 load byte of the expression
			scan_infix_expression:	
				la $t0, expression
				la $a1, output
				la $a2, stackOperation
				la $a3, tempNum
				
				la $a3, tempNum
				jal delete_string_of_number
				
				lb $t3, ($t0)
				
				loop_scan_infix_expression:
					#lb $t3, ($t0)
					
					beq $t3, '+', plus_and_minus
					beq $t3, '-', plus_and_minus
					beq $t3, '*', multiply_divide
					beq $t3, '/', multiply_divide
					beq $t3, '.', Invalid_number
					beq $t3, 'M', num
					beq $t3, '^', exponent
					beq $t3, '!', factory
					beq $t3, '(', openBracket_closeBracket
					beq $t3, ')', openBracket_closeBracket
					beq $t3, '\n', finish_scan
					beq $t3, '~', unary_negative
					beq $t3, '&', unary_positive
					j string_of_number
		
						finish_and_operate_scan:
							la $a0, space
							lb $t4, ($a0)
							sb $t4, ($a1)
							lb $t3, ($t0)
							addi $a1, $a1, 1
							#addi $t5, $t5, 1
							j loop_scan_infix_expression
						unary_negative:
							jal delete_string_of_number
							jal add_stack_unary
							
							j finish_and_operate_scan
						unary_positive:
							jal delete_string_of_number
							jal add_stack_unary
							
							j finish_and_operate_scan
						string_of_number:
							jal delete_string_of_number
							
							jal add_stack_string_of_number	
							j finish_and_operate_scan
						plus_and_minus:
							jal delete_string_of_number
							jal add_stack_plus_and_minus
							
							j finish_and_operate_scan_plus_and_minus
							
						multiply_divide:
							jal delete_string_of_number
							jal add_stack_multiply_divide
							
							j finish_and_operate_scan
						Invalid_number:
							j Invalid
							j finish_and_operate_scan
						num:
							jal delete_string_of_number
							jal add_stack_num
							j finish_and_operate_scan
						exponent:
							jal delete_string_of_number
							jal add_stack_exponent
							j finish_and_operate_scan_exponent_and_factory
						factory:
							jal delete_string_of_number
							jal add_stack_factory
							j  finish_and_operate_scan_exponent_and_factory
						openBracket_closeBracket:
							jal delete_string_of_number
							jal add_stack_openBracket_closeBracket
							j finish_and_operate_scan
							
						finish_and_operate_scan_exponent_and_factory:
							lb $t3, ($t0)
							
							la $a0, space
							lb $t4, ($a0)
							sb $t4, ($a1)
							addi $a1, $a1, 1
							j loop_scan_infix_expression
						delete_string_of_number:
							 la $a3, tempNum
    							loop_delete_tempNum:
      								lb $t3, ($a3)   
        							beqz $t3, end   
      					  			sb $zero, ($a3) 
        							addi $a3, $a3, 1  
        							j loop_delete_tempNum          
    							end:
   								jr $ra
   						add_stack_unary:
   							lb $t3, ($t0)
							sb $t3, ($a2)
							addi $a2, $a2, 1
							addi $t0, $t0, 1
							jr $ra
   							
						add_stack_string_of_number:
							la $a3, tempNum
							#	t3 load byte of the expression
							#	t4 false or true if having the point
							li $t4, 0
							
							
							
							checkBegin_add_stack_string_of_number:
								li $t4, 0
								lb $t3, ($t0)
								
								
								
								beq $t3, '\n', finish_string_of_number
								bgt $t3, '9', finish_string_of_number
								blt $t3, '0', finish_string_of_number
								
								
							looptempNum_add_stack_string_of_number:
								lb $t3, ($t0)
								beq $t3, '.', check_existed_add_stack_string_of_number
					
								bgt $t3, '9', finish_string_of_number
								blt $t3, '0', finish_string_of_number
							continue_add_stack_string_of_number:
								lb $t3, ($t0)
								sb $t3, ($a3)
								addi $t0, $t0, 1
								addi $a3, $a3, 1
					
								j looptempNum_add_stack_string_of_number
							check_existed_add_stack_string_of_number:
								beq $t4, 1, Invalid
								li $t4, 1
								j continue_add_stack_string_of_number
							finish_string_of_number:
								### add into output
								### stop when a3 is "n"
								### no need increasing t0
								la $a3, tempNum

								lb $t3, ($a3)
									loop_add_ouput_string_of_number:
										lb $t3, ($a3)
										beq $t3, 'n', finish_and_operate
										beq $t3, '\n', finish_and_operate
										beqz $t3, finish_and_operate
										addi $a3, $a3, 1
								
								
										sb $t3, ($a1)
										addi $a1, $a1, 1
										
										j loop_add_ouput_string_of_number
									finish_and_operate:
										#addi $t5, $t5, 1
										jr $ra
										
										
										
										
									
						add_stack_num:
							la $t4, M_number
							lb $t4, ($t4)
							sb $t4, ($a1)
							
							addi $a1, $a1, 1
							addi $t0, $t0, 1
							jr $ra
						add_stack_exponent:
							lb $t3, ($t0)
							sb $t3, ($a2)
							addi $a2, $a2, 1
							addi $t0, $t0, 1
							jr $ra
						add_stack_factory:
							lb $t3, ($t0)
							sb $t3, ($a2)
							addi $a2, $a2, 1
							addi $t0, $t0, 1
							jr $ra
						add_stack_plus_and_minus:
							li $t4, 1
							subi $a2, $a2, 1
							lb $t5, ($a2) ## the temporary of a2
							loop_add_stack_plus_and_minus:
								lb $t5, ($a2)
								beq $t5, '*', pop_operator
								beq $t5, '/', pop_operator
								beq $t5, '+', pop_operator
								beq $t5, '-', pop_operator
								beq $t5, '^', pop_operator
								beq $t5, '!', pop_operator
								beq $t5, '~', pop_operator
								beq $t5, '&', pop_operator
								j finish_add_stack_plus_and_minus
							pop_operator:
								la $a0, null
								lb $t6, ($a0)
								sb $zero, ($a2)
							
								sb $t5, ($a1)
								addi $a1, $a1, 1
								subi $a2, $a2, 1
								lb $t5, ($a2)
								
								la $a0, space
								lb $t4, ($a0)
								sb $t4, ($a1)
								addi $a1, $a1, 1
								
								j loop_add_stack_plus_and_minus
							finish_add_stack_plus_and_minus:
								addi $a2, $a2, 1
								lb $t3, ($t0)
								
								sb $t3, ($a2)

								addi $a2, $a2, 1
								addi $t0, $t0, 1
								
								
																
								jr $ra
							finish_and_operate_scan_plus_and_minus:
							
							
							lb $t3, ($t0)
							
							la $a0, space
							lb $t4, ($a0)
							sb $t4, ($a1)
							addi $a1, $a1, 1
							
							j loop_scan_infix_expression
						add_stack_multiply_divide:
							li $t4, 1
							subi $a2, $a2, 1
							lb $t5, ($a2) ## the temporary of a2
							
							loop_add_stack_multiply_divide:
								beq $t5, '*', pop_operator_multiply_devide
								beq $t5, '/', pop_operator_multiply_devide
								beq $t5, '^', pop_operator_multiply_devide
								beq $t5, '!', pop_operator_multiply_devide
								beq $t5, '~', pop_operator_multiply_devide
								beq $t5, '&', pop_operator_multiply_devide
								j finish_add_stack_multiply_divide
								
							pop_operator_multiply_devide:
								la $a0, null
								lb $t6, ($a0)
								sb $zero, ($a2)
							
								sb $t5, ($a1)
								addi $a1, $a1, 1
								subi $a2, $a2, 1
								lb $t5, ($a2)
								
								la $a0, space
								lb $t4, ($a0)
								sb $t4, ($a1)
								addi $a1, $a1, 1
								j loop_add_stack_multiply_divide
							
							finish_add_stack_multiply_divide:
								addi $a2, $a2, 1
								lb $t3, ($t0)
								
								sb $t3, ($a2)

								addi $a2, $a2, 1
								addi $t0, $t0, 1

								jr $ra
							
						add_stack_openBracket_closeBracket:
							lb $t3, ($t0)
							beq $t3, '(', add_stack_only
							beq $t3, ')', remove_stack_adjust
							
							add_stack_only:	
								lb $t3, ($t0)
								
								sb $t3, ($a2)
								addi $a2, $a2, 1
								addi $t0, $t0, 1
								
								
								jr $ra
							remove_stack_adjust:
								###	t4 temporary of moving
								li $t4, 1
								subi $a2, $a2, 1
								lb $t3, ($a2)
								loop_find_openBracket:
								
									beq $t3, '(', finish_and_operate_find_openBracket
									beqz $t3, Invalid # check whether existing the open_bracket
									pop_into_ouput:
										lb $t3, ($a2)
										la $a0, null
										lb $t5, ($a0)
										sb $zero, ($a2)
										subi $a2, $a2, 1
										
										sb $t3, ($a1)
										addi $a1, $a1, 1
										
										lb $t3, ($a2)
										
										la $a0, space
										lb $t4, ($a0)
										sb $t4, ($a1)
										addi $a1, $a1, 1
										j loop_find_openBracket
								finish_and_operate_find_openBracket:
									la $a0, null
									lb $t5, ($a0)
									sb $zero, ($a2)
									addi $t0, $t0, 1	
									jr $ra
									
								
						
						
							
					finish_scan:
						###	Let try to pop all remaining one in StackOperation
						move_to_final_stackOperation:
							la $a2, stackOperation
							li $t1, 0
							loop_move_to_final_stackOperation:
								lb $t3, ($a2)
								beqz $t3, check_empty
								continue_loop_move_to_final_stackOperation:
								beq $t3, 'n',  operate_move_to_final_stackOperation
								beq $t3, '\n',  operate_move_to_final_stackOperation
								
								li $t1, 1
								addi $a2, $a2, 1
								
								j loop_move_to_final_stackOperation
						check_empty:
							beq $t1, 0, print_postfix
							beq $t1, 1, operate_move_to_final_stackOperation
							
						operate_move_to_final_stackOperation:
							
							subi $a2, $a2, 1
							la $t4, stackOperation

							j loop_pop_all_remaining
						loop_pop_all_remaining:

							#blt $a2, 0, print_postfix
							beq $a2, $t4, operate_final_pop_all_remaining
							lb $t3, ($a2)
							
							beqz $t3, print_postfix
							beq $t3, 'n', operate_loop_pop_all_remaining
							beq $t3, '\n', operate_loop_pop_all_remaining
							beqz $a2, print_postfix
							
							
							
							subi $a2, $a2, 1
							sb $t3, ($a1)
							addi $a1, $a1, 1
							
							
							la $a0, space
							lb $t5, ($a0)
							sb $t5, ($a1)
							addi $a1, $a1, 1
							
							
							j loop_pop_all_remaining
							
						 operate_loop_pop_all_remaining:
						 	subi $a2, $a2, 1
						 	j loop_pop_all_remaining	
						print_postfix:
							#la $a1, output
							
							#li $v0, 4
							#move $a0, $a1
							#syscall
							
							#la $a2, newline
							#move $a0, $a2
							#syscall
							

							j calculate_postfix
						operate_final_pop_all_remaining:
							lb $t3, ($a2)

							sb $t3, ($a1)
							addi $a1, $a1, 1
							
							j print_postfix
				print_element:
					subi $a2, $a2, 8
					l.d $f18, ($a2)
					
					#li $v0, 3
					#mov.d $f12, $f18
					#syscall
					
					#la $a0, newline
					#li $v0, 4
					#move $a0, $a0
					#syscall
					
					addi $a2, $a2, 8
					jr $ra			
						
				calculate_postfix:
					la $a1, output
					la $a2, stackOutput
					li $t1, 0
					
					
					
					loop_calculate_postfix:
						#jal print_element
						#la $t1, size
						lb $t3, ($a1)
						beqz $t3, calculate
						beq $t3, '\n', calculate
						li $t4, 0 ## not check
						##TH1 gap so
						##TH2 gap toan tu
						##TH3 gap khoang cach
						beq $t3, ' ', move_space
						beq $t3, '+', move_plus
						beq $t3, '-', move_minus
						beq $t3, '*', move_multiple
						beq $t3, '/', move_divide
						beq $t3, 'M', move_M
						beq $t3, '^', move_exponent
						beq $t3, '!', move_factory
						beq $t3, '~', move_unary_minus
						beq $t3, '&', move_unary_plus
						j move_num
					
							check_enough_num_stack_plus:
								beq $t4, 1, continue_move_plus
								blt $t1, 2, Invalid
								li $t4, 1
								j continue_move_plus
							
							check_enough_num_stack_minus:	
								
								beq $t4, 1, continue_move_minus

								blt $t1, 2, Invalid
								li $t4, 1
								j continue_move_minus
								
							check_enough_num_stack_multiply:
								beq $t4, 1, continue_move_multiply
								blt $t1, 2, Invalid
								li $t4, 1
								j continue_move_multiply
								
							check_enough_num_stack_divide:
								beq $t4, 1, continue_move_divide
								blt $t1, 2, Invalid
								li $t4, 1
								j continue_move_divide
							
							check_enough_num_stack_exponent:
								beq $t4, 1, continue_move_exponent
								blt $t1, 2, Invalid
								li $t4, 1
								j continue_move_exponent
								
							check_enough_num_stack_factory:
								beq $t4, 1, continue_move_factory
								blt $t1, 1, Invalid
								li $t4, 1
								j continue_move_factory
							check_enough_num_stack_unary_minus:
								beq $t4, 1, continue_move_unary_minus
								blt $t1, 1, Invalid
								li $t4, 1
								j continue_move_unary_minus
							check_enough_num_stack_unary_plus:
								beq $t4, 1, continue_move_unary_plus
								blt $t1, 1, Invalid
								li $t4, 1
								j continue_move_unary_plus
							move_space:
								addi $a1, $a1, 1
								j loop_calculate_postfix
							move_unary_minus:
							
								j check_enough_num_stack_unary_minus
								continue_move_unary_minus:
								subi $a2, $a2, 8
								l.d $f18, ($a2)
								l.d $f20, minus
								mul.d $f18, $f18, $f20
																										
								sdc1 $f18, ($a2)
								addi $a2, $a2, 8
								addi $a1, $a1, 1
								
								j loop_calculate_postfix
								
							move_unary_plus:
								j check_enough_num_stack_unary_plus
								continue_move_unary_plus:
								subi $a2, $a2, 8
								l.d $f18, ($a2)
								l.d $f20, one
								mul.d $f18, $f18, $f20
								
								sdc1 $f18, ($a2)
								addi $a2, $a2, 8
								
								addi $a1, $a1, 1
								j loop_calculate_postfix
							move_plus:
								## pop two numbers from stack						
								j check_enough_num_stack_plus
								continue_move_plus:
								subi $a2, $a2, 8				
								l.d $f18, ($a2)
								subi $a2, $a2, 8
								l.d $f20, ($a2)
								
								#addi $a2, $a2, 8 #use to add final num
								
								add.d $f22, $f18, $f20
								sdc1 $f22, ($a2)
								addi $a2, $a2, 8
								
								addi $a1, $a1, 1 #move to another element
								subi $t1, $t1, 1 #decrease size
								
								
								j loop_calculate_postfix
								
					
							move_minus:
								## pop two numbers from stack
								j check_enough_num_stack_minus
								continue_move_minus:
								
								subi $a2, $a2, 8
								
								l.d $f18, ($a2)
								
								subi $a2, $a2, 8
								l.d $f20, ($a2)
								
								#addi $a2, $a2, 8 #use to add final num
								
								sub.d $f22, $f20, $f18
								sdc1 $f22, ($a2)
								addi $a2, $a2, 8
								
								addi $a1, $a1, 1 #move to another element
								subi $t1, $t1, 1 #decrease size
								jal print_element
								j loop_calculate_postfix
					
							move_multiple:
								## pop two numbers from stack
								j check_enough_num_stack_multiply
								continue_move_multiply:
								
								subi $a2, $a2, 8
								
								l.d $f18, ($a2)
								
								subi $a2, $a2, 8
								l.d $f20, ($a2)
								
								#addi $a2, $a2, 8 #use to add final num
								
								mul.d $f22, $f18, $f20
								sdc1 $f22, ($a2)
								addi $a2, $a2, 8
								
								addi $a1, $a1, 1 #move to another element
								subi $t1, $t1, 1 #decrease size
								j loop_calculate_postfix
					
							move_divide:
								## pop two numbers from stack
								j check_enough_num_stack_divide
								continue_move_divide:
								
								subi $a2, $a2, 8
								
								l.d $f18, ($a2)
								
								subi $a2, $a2, 8
								l.d $f20, ($a2)
								
								#addi $a2, $a2, 8 #use to add final num
								
								div.d $f22, $f20, $f18
								sdc1 $f22, ($a2)
								addi $a2, $a2, 8
								
								addi $a1, $a1, 1 #move to another element
								subi $t1, $t1, 1 #decrease size
								j loop_calculate_postfix
					
							move_M:
								sdc1 $f10, ($a2)
								addi $a2, $a2, 8
								addi $a1, $a1, 1
								addi $t1, $t1, 1 #increase size
								j loop_calculate_postfix
						
					
							move_exponent:
								## pop two numbers from stack
								j check_enough_num_stack_exponent
								continue_move_exponent:
								subi $a2, $a2, 8
								
								l.d $f18, ($a2)
			
								#li $v0, 3
								#mov.d $f12, $f18
								#syscall
								
								#la $a0, newline
								#li $v0, 4
								#move $a0, $a0
								#syscall
																		
								subi $a2, $a2, 8
								l.d $f20, ($a2)
								
								
								#li $v0, 3
								#mov.d $f12, $f20
								#syscall
								
								#la $a0, newline
								#li $v0, 4
								#move $a0, $a0
								#syscall
								#addi $a2, $a2, 8 #use to add final num
								
								
									### calculate exponent
									
										#mov.d $f18, $f22 ## 5
										l.d $f22, zero
										add.d $f22, $f22, $f18
										#mov.d $f20, $f24 ## 3
										l.d $f24, zero
										add.d $f24, $f24, $f20
										
										
										l.d $f26, zero ## milestone to stop
										l.d $f28, one ## number one, save the result
										l.d $f30, one ## temp
										
										c.lt.d $f22, $f26
										bc1t loop_calculate_exponent_minus
										j loop_calculate_exponent
										loop_calculate_exponent_minus:
											c.eq.d $f22, $f26
											bc1t finish_loop_calculate_exponent
											
											add.d $f22, $f22, $f30
											div.d $f0, $f30, $f24
											mul.d $f28, $f28, $f0
											j loop_calculate_exponent_minus
								
										loop_calculate_exponent:
											
											#li $v0, 3
											#mov.d $f12, $f22
											#syscall
											
											#li $v0, 3
											#mov.d $f12, $f26
										#	syscall
								
											c.eq.d $f22, $f26
											bc1t  finish_loop_calculate_exponent
											
															#la $a0, DEBUG
								#li $v0, 4
								#move $a0, $a0
								#syscall
											c.lt.d $f22, $f26
											bc1t Invalid
											
											mul.d $f28, $f28, $f24
											sub.d $f22, $f22, $f30
											
											#li $v0, 3
											#mov.d $f12, $f28
											#syscall
											
											#la $a0, newline
											#li $v0, 4
											#move $a0, $a0
											#syscall
											
											
											
											j loop_calculate_exponent
										finish_loop_calculate_exponent:
											sdc1 $f28, ($a2)
											addi $a2, $a2, 8
											addi $a1, $a1, 1  #move to another element
											subi $t1, $t1, 1  #decrease size
		#jal print_element
		sub.d $f22, $f22, $f22
		sub.d $f24, $f24, $f24
											j loop_calculate_postfix
					
							move_factory:
								j check_enough_num_stack_factory
								continue_move_factory:
								
								subi $a2, $a2, 8
								
								l.d $f18, ($a2)
	
								#addi $a2, $a2, 8 #use to add final num
								
								#mov.d $f18, $f20 # store the value of number
								l.d $f20, zero
								add.d $f20, $f20, $f18
								l.d $f22, one # result
								l.d $f24, one # minus
								l.d $f26, zero
								loop_calculate_factory:
									c.eq.d $f20, $f26
									bc1t finish_loop_calculate_factory
									c.lt.d $f20, $f26
									bc1t Invalid
									
									mul.d $f22, $f22, $f20
									sub.d $f20, $f20, $f24
									
									j loop_calculate_factory
									
								finish_loop_calculate_factory:
									sdc1 $f22, ($a2)
									addi $a2, $a2, 8
									addi $a1, $a1, 1
									
									sub.d $f22, $f22, $f22
									#jal print_element
									j loop_calculate_postfix
									
							move_num:
								jal delete_string_of_number
								la $a3, tempNum
								li $t4, 0
								
								
								checkBegin:
									li $t4, 0
									lb $t3, ($a1)
									beq $t3, '\n', exit
									bgt $t3, '9', printNum
									blt $t3, '0', printNum
								loop_tempNum:
									lb $t3, ($a1)
									beq $t3, '.', check_existed
					
									bgt $t3, '9', printNum
									blt $t3, '0', printNum
								continue:
									sb $t3, ($a3)
									addi $a1, $a1, 1
									addi $a3, $a3, 1
									
									j loop_tempNum
								printNum:
									la $a3, tempNum	
									
									#li $v0, 4
									#move $a0, $a3
									#syscall
									
									#la $a3, newline
									#li $v0, 4
									#move $a0, $a3
									#syscall
									
									j string_convert_float
								string_convert_float:
									la $a3, tempNum
									###
									## t5 the number before the dot
									## t6 the number after the dot
									## t3 load byte of the expression 
									li $t5, 0
									li $t6, 0
									
									check_Before_Float:
										lb $t3, ($a3)
										beq $t3, '.', check_After_Float
										beq $t3, '\0', Calculate_Num_Float
						
										addi $t5, $t5, 1
										addi $a3, $a3, 1
						
										j check_Before_Float
										
									check_After_Float:
										addi $a3, $a3, 1
										lb $t3, ($a3)
							
										loop_check_After_Float:
											lb $t3, ($a3)
							
											beq $t3, '\0', Calculate_Num_Float
											addi $t6, $t6, 1
											addi $a3, $a3, 1
								
											j loop_check_After_Float
									Calculate_Num_Float:
										###
										## $t7 ASCIIZ '0'
										## $f2 store the decimal Number
										la $a3, tempNum
										#beq $t5, 1, sum_before_dot_only_one
										subi $t5, $t5, 1
										l.d $f2, zero
										loop_Calculate_Before_Dot:
											beqz $t5, sum_before_dot_only_one
											# t8 the temporary number of loop exponent of ten
											# f6 the result after the loop_exponent_of_ten
											lb $t3, ($a3)
											move $t8, $t5
											l.d $f6, one
											l.d $f14, ten
											addi $a3, $a3, 1
											subi $t5, $t5, 1
										loop_exponent_of_ten:
											beqz $t8, sum_before_dot
											subi $t8, $t8, 1
									
											mul.d $f6, $f6, $f14
									
											j loop_exponent_of_ten
									
										sum_before_dot:
											jal convert_integer_double
											mul.d $f8, $f6, $f4
											add.d $f2, $f2, $f8
								
											j loop_Calculate_Before_Dot
								
								
										sum_before_dot_only_one:
											#la $a3, tempNum
											lb $t3, ($a3)
											jal convert_integer_double
											add.d $f2, $f2, $f4
								
											j loop_Calculate_After_Dot
								
										loop_Calculate_After_Dot:
								
								
											addi $a3, $a3, 2
											lb $t3, ($a3)
											beq $t6, 0, print_float_number
								
											beq $t3, '\0', print_float_number
											li $t8, 0
											li $t9, 0
											l.d $f6, floating_point
											lb $t3, ($a3)
											#addi $a3, $a3, 1
										continue_loop_Calculate_After_Dot:
											# t8 the temporary number of loop exponent of floating 0.1
											# f6 the result after the loop_exponent_of_0.1
											# t9 the temporary of the loop (following by $t8)
											bge $t8, $t6, print_float_number
											add $t9, $t8, $t9
											addi $t8, $t8, 1
											l.d $f6, floating_point
											l.d $f16, floating_point
											lb $t3, ($a3)
									
									
									
										loop_exponent_of_floating_point:
									
											beqz $t9, sum_after_dot
											subi $t9, $t9, 1
											mul.d $f6, $f6, $f16
										
											j loop_exponent_of_floating_point
									
										sum_after_dot:
											lb $t3, ($a3)
											jal convert_integer_double
											mul.d $f4, $f6, $f4
											add.d $f2, $f2, $f4
											addi $a3, $a3, 1
											j continue_loop_Calculate_After_Dot
										sum_after_dot_only_one:
											lb $t3, ($a3)
											jal convert_integer_double
											l.d $f6, floating_point
											mul.d $f4, $f4, $f6
											add.d $f2, $f2, $f4
								
											j print_float_number
											
											
										print_float_number:
											
											#li $v0, 3
											#mov.d $f12, $f2
											#syscall
											
											#la $a0, newline
											#li $v0, 4
											#move $a0, $a0
											#syscall
											
											sdc1 $f2, ($a2)
											addi $a2, $a2, 8
											addi $t1, $t1, 1
											
											#jal print_element
											j push_stackOutput
										
							
										convert_integer_double:
											beq $t3, '0', change0
											beq $t3, '1', change1
											beq $t3, '2', change2
											beq $t3, '3', change3
											beq $t3, '4', change4
											beq $t3, '5', change5
											beq $t3, '6', change6
											beq $t3, '7', change7
											beq $t3, '8', change8
											beq $t3, '9', change9
								
								
											### f4 temporay store
										change0:
											l.d $f4, zero
											#add.d $f2, $f2, $f4
								
											jr $ra
										change1:
											l.d $f4, one
											#add.d $f2, $f2, $f4
								
											jr $ra
										change2:
											l.d $f4, two
											#add.d $f2, $f2, $f4
								
											jr $ra
										change3:
											l.d $f4, three
											#add.d $f2, $f2, $f4
								
											jr $ra
										change4:
											l.d $f4, four
											#add.d $f2, $f2, $f4
								
											jr $ra
										change5:
											l.d $f4, five
											#add.d $f2, $f2, $f4
								
											jr $ra
										change6:
											l.d $f4, six
											#add.d $f2, $f2, $f4
								
											jr $ra
										change7:
											l.d $f4, seven
											#add.d $f2, $f2, $f4
								
											jr $ra
										change8:
											l.d $f4, eight
											#add.d $f2, $f2, $f4
								
											jr $ra
										change9:
											l.d $f4, nine
											#add.d $f2, $f2, $f4
								
											jr $ra
										
								check_existed:
									beq $t4, 1, Invalid
									li $t4, 1
									j continue
								
								push_stackOutput:
									
									j loop_calculate_postfix
				
					calculate:
						la $a0, Result
						li $v0, 4
						move $a0, $a0
						syscall
						
						li $v0, 15       
						move $a0, $s0    
						la $a1, Result     
						li $a2, 8   
						syscall          
						
						la $a3, stackOutput
						l.d $f2, ($a3)
						l.d $f30, zero
						c.eq.d $f2, $f30
						bc1t print_zero
						continue_calculate:
						l.d $f30, max
						c.le.d $f2, $f30
						bc1f re_input
						l.d $f30, min
						c.le.d $f2, $f30
						bc1t re_input
						
						l.d $f10, zero
						add.d $f10, $f10, $f2
						li $v0, 3
						mov.d $f12, $f2
						syscall
						
						jal float_to_string
						
						la $a0, newline
						li $v0, 4
						move $a0, $a0
						syscall
						
						li $v0, 15       
						move $a0, $s0    
						la $a1, newline     
						li $a2, 1   
						syscall         
						
						
						j reset_all
					print_zero:
						sub.d $f10, $f10, $f10
						la $a3, zero_string
						li $v0, 15       
						move $a0, $s0    
						la $a1, zero_string   
						li $a2, 1   
						syscall 
						
						li $v0, 3
						mov.d $f12, $f2
						syscall
						
						li $v0, 15       
						move $a0, $s0    
						la $a1, newline   
						li $a2, 1   
						syscall 
						
						li $v0, 15       
						move $a0, $s0    
						la $a1, newline   
						li $a2, 1   
						syscall 
						
						li $v0, 4
						la $a0, newline
						move $a0, $a0
						syscall
						
						j reset_all
						
					re_input:
						la $a0, out_of_range
						li $v0, 4
						move $a0, $a0
						syscall
						
						
						
						li $v0, 15       
						move $a0, $s0    
						la $a1, out_of_range    
						li $a2, 98   
						syscall          
						
						
						
						j reset_all
					
					move_negative_positive:
						l.d $f4, minus
						mul.d $f2, $f2, $f4
						li $t9, 1
						j continue_float_to_string
					float_to_string:
						li $t9, 0
						li $s4, 0
						l.d $f4, zero
						c.lt.d $f2, $f4
						bc1t move_negative_positive
						
						continue_float_to_string:
						l.d $f4, one
						div.d $f6, $f2, $f4
	
						
						
						cvt.w.d $f8, $f6
						mfc1.d $s5, $f8	
						
						
						
						
						
						mtc1.d $s5, $f8
						cvt.d.w $f8, $f8
						bne $s5, 0, continue_float_to_string_second
						l.d $f4, zero
						c.eq.d $f6, $f4
						bc1f print_zero_into_file
						
						l.d $f4, one
						j continue_float_to_string_second
						print_zero_into_file:
							li $s4, 1
							l.d $f4, one
							j continue_float_to_string_second
						continue_float_to_string_second:
						div.d $f8, $f8, $f4
	
						#li $v0, 3
						#mov.d $f12, $f8
						#syscall
	
						#l.d $f8, twelve
						sub.d $f8, $f2, $f8
	
	
						#li $v0, 1
						#move $a0, $t1
						#syscall
	
	
						###########################
						#li $v0, 3
						#mov.d $f12, $f8
						#syscall
	
						#la $a0, newline
						#li $v0, 4
						#move $a0, $a0
						#syscall
	
						#li $v0, 1
						#move $a0, $t1
						#syscall
						############################
	
						la $a3, string_converted
	
	
						li $t2, 10
						li $t3, 0
						li $t5, 10 # result
						li $t7, 0
	
						##### s2 the integer part
						## s3 the length of integer part
						li $s2, 0
						add $s2, $s2, $s5
	
						li $s3, 0
						loop_calculate_length:
						
						
						beq $s5, 0, print_length
						addi $s3, $s3, 1
	
						div $s5, $t2 
						mflo $t6
						mfhi $t4
		
						move $s5, $t6
		
						#li $v0, 1
						#move $a0, $t6
						#syscall
		
						j loop_calculate_length
		
		
					print_length:	
						
						
						#li $v0, 1
						#move $a0, $s3
						#syscall
		
						j store_string
		
					store_string:
						
	
						add $a3, $a3, $s3
						subi $a3, $a3, 1
						#addi $a3, $a3, 2
					loop_store_string:
						
					
						beqz $s2, print_string
			
						div $s2, $t2
						mfhi $t6
						mflo $t4
			
						move $s2, $t4
			
						#li $v0, 1
						#move $a0, $t6
						#syscall
			
						addi $t6, $t6, 48
						sb $t6, 0($a3)
						subi $a3, $a3, 1
						j loop_store_string
			
					print_string:
						
						j check_DoubleNumber
					check_DoubleNumber:
						

						l.d $f14, zero
						c.eq.d $f8, $f14
						bc1t continue_check_DoubleNumber
						j addDot
						continue_check_DoubleNumber:
							beq $t9, 1, add_minus_sign_check_DoubleNumber
							continue_continue_check_zero:
							beq $s4, 1, add_zero_at_beginning
							continue_continue_check_DoubleNumber:
							la $a3, string_converted
							li $v0, 15       
							move $a0, $s0    
							la $a1, string_converted     
							li $a2, 32   
							syscall          
							
							
							li $v0, 15       
							move $a0, $s0    
							la $a1, newline     
							li $a2, 1   
							syscall          
							jr $ra	
							
							add_minus_sign_check_DoubleNumber:	
									
							li $v0, 15       
							move $a0, $s0    
							la $a1, minus_sign    
							li $a2, 1   
							syscall          
							
							j continue_continue_check_zero
							add_zero_at_beginning:
							la $a0, DEBUG
							li $v0, 4
							move $a0, $a0
							syscall
							
							li $v0, 15       
							move $a0, $s0    
							la $a1, zero_string   
							li $a2, 1   
							syscall   
							j continue_continue_check_DoubleNumber
											
					addDot:
						
					
						la $a3, string_converted
						add $a3, $a3, $s3
						la $a0, dot
			
						lb $t6, ($a0)
						sb $t6, ($a3)
						addi $a3, $a3, 1
			
						j double_part
					double_part:
						li $t6, 0
						sub.d $f14, $f14, $f14
						l.d $f16, one
						l.d $f18, ten
						sub $t8, $t8, $t8
						addi $t8, $t8, 16
			
					loop_double_part:
						beqz $t8, print_entire_number
						c.eq.d $f14, $f8
						bc1t print_entire_number
						mul.d $f8, $f8, $f18
						div.d $f20, $f8, $f16
						cvt.w.d $f22, $f20
						mfc1.d $t6, $f22
				
				
						#li $v0, 1
						#move $a0, $t6
						#syscall
				
						#la $a0, newline
						#li $v0, 4
						#move $a0, $a0
						#syscall
				
				
						subi $t8, $t8, 1
						addi $t6, $t6, 48
						sb $t6, 0($a3)
						addi $a3, $a3, 1
						subi $t6, $t6, 48
				
				
						mtc1 $t6, $f30
						cvt.d.w $f30, $f30
				
						#li $v0, 1
						#move $a0, $t6
						#syscall
				
						#li $v0, 3
			        		#mov.d $f12, $f30
						#syscall
				
						sub.d $f8, $f8, $f30
				
				
				
						#la $a0, newline
						#li $v0, 4
						#move $a0, $a0
						#syscall
						j loop_double_part
		
					print_entire_number:
						#li $v0, 4	
						#la $a0, newline
						#move $a0, $a0
						#syscall
			
						#la $a3, string_converted
						#li $v0, 4
						#move $a0, $a3
						#syscall
						
						beq $t9, 1, add_minus_sign
						continue_check_number_zero:
						beq $s4, 1, add_number_zero_string
						continue_print_entire_number:
						li $v0, 15       
						move $a0, $s0    
						la $a1, string_converted     
						li $a2, 32   
						syscall          
						
						li $v0, 15       
						move $a0, $s0    
						la $a1, newline     
						li $a2, 1   
						syscall          
						
						li $v0, 15       
						move $a0, $s0    
						la $a1, newline     
						li $a2, 1   
						syscall          
						jr $ra
					add_minus_sign:
						li $v0, 15       
						move $a0, $s0   
						la $a1, minus_sign    
						li $a2, 1   
						syscall         
						
						j continue_check_number_zero
					add_number_zero_string:
						li $v0, 15       
						move $a0, $s0   
						la $a1, zero_string    
						li $a2, 1   
						syscall   
						j continue_print_entire_number
					reset_all:
						la $a0, null
						lb $t1, ($a0)
						
						la $a2, expression
						lb $t2, ($a2)
						jal loop_erase
						
						la $a2, string_converted
						lb $t2, ($a2)
						jal loop_erase
						
						la $a2, stackOperation
						lb $t2, ($a2)
						jal loop_erase
						
						la $a2, stackOutput
						lb $t2, ($a2)
						jal loop_erase
						
						la $a2, tempNum
						lb $t2, ($a2)
						jal loop_erase
						
						la $a2, output
						lb $t2, ($a2)
						jal loop_erase
						
						li $t5, 0
						sub.d $f30, $f30, $f30
						
						li $t2, 0
						
						j loop
					loop_erase:
						lb $t2, ($a2)
						beq $t2, '\0', finish
						sb $t1, ($a2)
						addi $a2, $a2, 1
						
						j loop_erase
						
						
					finish:
						jr $ra
					
						
							
						
				
										
	exit:
	li $v0, 16
	move $a0, $s0
	syscall
	
	li $v0, 10
	syscall

					
				
		
